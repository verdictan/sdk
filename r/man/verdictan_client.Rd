\name{verdictan_client}
\alias{verdictan_client}
\title{Create a Verdictan client}
\usage{verdictan_client(base, token)}
\arguments{
  \item{base}{The control-plane origin or gateway URL with an optional \code{/v1} path.}
  \item{token}{The API token for this service.}
}
\description{Create a separate client for each service. Use HTTPS for remote hosts.}
\value{A list of functions. Each function returns a list with the HTTP status and body.}
\examples{
\dontrun{
api <- verdictan_client(Sys.getenv("VERDICTAN_API_URL"), Sys.getenv("VERDICTAN_API_TOKEN"))
api$agents()
}
}
