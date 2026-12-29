package verdictan

import (
	"context"
	"errors"
	"io"
	"net/http"
	"net/url"
	"strings"
	"time"
)

type Client struct {
	base, token string
	http        *http.Client
}

type Response struct {
	Status int
	Body   string
}

func New(base, token string) (*Client, error) {
	u, err := url.Parse(base)
	if err != nil || (u.Scheme != "https" && u.Scheme != "http") || u.Host == "" || u.User != nil || u.RawQuery != "" || u.Fragment != "" || (strings.TrimSuffix(u.Path, "/") != "" && strings.TrimSuffix(u.Path, "/") != "/v1") {
		return nil, errors.New("invalid Verdictan URL")
	}
	return &Client{u.Scheme + "://" + u.Host + "/v1/", token, &http.Client{
		Timeout:       60 * time.Second,
		CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse },
	}}, nil
}

func (c *Client) Request(ctx context.Context, method, path, body string) (Response, error) {
	req, err := http.NewRequestWithContext(ctx, method, c.base+path, strings.NewReader(body))
	if err != nil {
		return Response{}, err
	}
	req.Header.Set("Authorization", "Bearer "+c.token)
	req.Header.Set("Accept", "application/json")
	if body != "" {
		req.Header.Set("Content-Type", "application/json")
	}
	res, err := c.http.Do(req)
	if err != nil {
		return Response{}, err
	}
	defer res.Body.Close()
	data, err := io.ReadAll(res.Body)
	return Response{res.StatusCode, string(data)}, err
}

func (c *Client) Agents(ctx context.Context) (Response, error) {
	return c.Request(ctx, "GET", "agents", "")
}

func (c *Client) Gateways(ctx context.Context) (Response, error) {
	return c.Request(ctx, "GET", "gateways", "")
}

func (c *Client) Teams(ctx context.Context) (Response, error) {
	return c.Request(ctx, "GET", "teams", "")
}

func (c *Client) Policies(ctx context.Context) (Response, error) {
	return c.Request(ctx, "GET", "policies", "")
}

func (c *Client) Models(ctx context.Context) (Response, error) {
	return c.Request(ctx, "GET", "models", "")
}

func (c *Client) Chat(ctx context.Context, body string) (Response, error) {
	return c.Request(ctx, "POST", "chat/completions", body)
}

func (c *Client) Responses(ctx context.Context, body string) (Response, error) {
	return c.Request(ctx, "POST", "responses", body)
}
