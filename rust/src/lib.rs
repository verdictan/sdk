#![doc = include_str!("../README.md")]

use reqwest::{
    blocking,
    header::{HeaderValue, ACCEPT, AUTHORIZATION, CONTENT_TYPE},
    redirect::Policy,
    Method, Url,
};
use std::{fmt, time::Duration};

#[derive(Debug)]
pub enum Error {
    InvalidBase,
    InvalidToken,
    InvalidRequest,
    Transport(reqwest::Error),
}

impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidBase => {
                f.write_str("Use an HTTP or HTTPS origin with an optional /v1 path")
            }
            Self::InvalidToken => f.write_str("Supply a valid Verdictan token"),
            Self::InvalidRequest => {
                f.write_str("Supply an HTTP method and a path relative to /v1/")
            }
            Self::Transport(error) => error.fmt(f),
        }
    }
}

impl std::error::Error for Error {}

impl From<reqwest::Error> for Error {
    fn from(error: reqwest::Error) -> Self {
        Self::Transport(error.without_url())
    }
}

#[derive(Debug)]
pub struct Response {
    pub status: u16,
    pub body: String,
}

#[derive(Clone)]
pub struct Client {
    http: blocking::Client,
    base: Url,
    authorization: HeaderValue,
}

impl Client {
    pub fn new(base: &str, token: &str) -> Result<Self, Error> {
        let mut base = Url::parse(base).map_err(|_| Error::InvalidBase)?;
        if !matches!(base.scheme(), "https" | "http")
            || !base.has_host()
            || !base.username().is_empty()
            || base.password().is_some()
            || base.query().is_some()
            || base.fragment().is_some()
            || !matches!(base.path(), "/" | "/v1" | "/v1/")
        {
            return Err(Error::InvalidBase);
        }
        base.set_path("/v1/");
        if token.is_empty() || token.bytes().any(|b| !b.is_ascii_graphic()) {
            return Err(Error::InvalidToken);
        }
        let mut authorization =
            HeaderValue::from_str(&format!("Bearer {token}")).map_err(|_| Error::InvalidToken)?;
        authorization.set_sensitive(true);
        let http = blocking::Client::builder()
            .redirect(Policy::none())
            .timeout(Duration::from_secs(60))
            .build()?;
        Ok(Self {
            http,
            base,
            authorization,
        })
    }

    /// Send a request to a path relative to `/v1/`, including any encoded query.
    pub fn request(&self, method: &str, path: &str, body: Option<&str>) -> Result<Response, Error> {
        let method = Method::from_bytes(method.as_bytes()).map_err(|_| Error::InvalidRequest)?;
        if path.is_empty()
            || path.starts_with('/')
            || path.contains(['\\', '#'])
            || path.chars().any(char::is_control)
        {
            return Err(Error::InvalidRequest);
        }
        let url = self.base.join(path).map_err(|_| Error::InvalidRequest)?;
        if url.origin() != self.base.origin()
            || !url.path().starts_with("/v1/")
            || !url.username().is_empty()
            || url.password().is_some()
            || url.as_str() != format!("{}{path}", self.base)
        {
            return Err(Error::InvalidRequest);
        }
        let mut req = self
            .http
            .request(method, url)
            .header(AUTHORIZATION, self.authorization.clone())
            .header(ACCEPT, "application/json");
        if let Some(json) = body {
            req = req
                .header(CONTENT_TYPE, "application/json")
                .body(json.to_owned());
        }
        let result = req.send()?;
        Ok(Response {
            status: result.status().as_u16(),
            body: result.text()?,
        })
    }

    pub fn agents(&self) -> Result<Response, Error> {
        self.request("GET", "agents", None)
    }

    pub fn gateways(&self) -> Result<Response, Error> {
        self.request("GET", "gateways", None)
    }

    pub fn teams(&self) -> Result<Response, Error> {
        self.request("GET", "teams", None)
    }

    pub fn policies(&self) -> Result<Response, Error> {
        self.request("GET", "policies", None)
    }

    pub fn models(&self) -> Result<Response, Error> {
        self.request("GET", "models", None)
    }

    pub fn chat(&self, body: &str) -> Result<Response, Error> {
        self.request("POST", "chat/completions", Some(body))
    }

    pub fn responses(&self, body: &str) -> Result<Response, Error> {
        self.request("POST", "responses", Some(body))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rejects_invalid_credentials_and_origins() {
        for base in [
            "file:///tmp",
            "https://a:b@host",
            "https://host/foo",
            "https://host?q=1",
            "https://host/#x",
        ] {
            assert!(matches!(Client::new(base, "test"), Err(Error::InvalidBase)));
        }
        for token in ["", "a\r\nInjected: header", " "] {
            assert!(matches!(
                Client::new("https://example.org", token),
                Err(Error::InvalidToken)
            ));
        }
    }

    #[test]
    fn keeps_credentials_on_the_configured_api() {
        let client = Client::new("https://example.org/v1", "test").unwrap();
        assert!(client.authorization.is_sensitive());
        for path in [
            "//other.example/v1/",
            "https://other.example/v1/",
            "../admin",
            "%2e%2e/admin",
            "/v1/models",
            "models#x",
        ] {
            assert!(matches!(
                client.request("GET", path, None),
                Err(Error::InvalidRequest)
            ));
        }
    }
}
