using namespace System.Net.Http

class VerdictanClient {
    hidden [string] $Prefix
    hidden [string] $Token
    hidden static [HttpClient] $Transport

    static VerdictanClient() {
        $handler = [HttpClientHandler]::new()
        $handler.AllowAutoRedirect = $false
        $handler.UseCookies = $false
        [VerdictanClient]::Transport = [HttpClient]::new($handler)
        [VerdictanClient]::Transport.Timeout = [TimeSpan]::FromSeconds(60)
    }

    VerdictanClient([uri] $url, [string] $credential) {
        if ($url.Scheme -notin 'http','https' -or $url.UserInfo -or $url.Query -or
            $url.Fragment -or $url.AbsolutePath -cnotin '/', '/v1', '/v1/' -or
            !$credential -or $credential -match '[^!-~]') { throw 'Invalid Verdictan URL or token' }
        $this.Prefix = $url.GetLeftPart([UriPartial]::Authority) + '/v1/'
        $this.Token = $credential
    }

    [object] Request([string] $method, [string] $path, [string] $body) {
        $req = [HttpRequestMessage]::new([HttpMethod]::new($method), $this.Prefix + $path)
        $res = $null
        try {
            $req.Headers.Add('Authorization', 'Bearer ' + $this.Token)
            $req.Headers.Add('Accept', 'application/json')
            if ($body) { $req.Content = [StringContent]::new($body, [Text.Encoding]::UTF8, 'application/json') }
            $res = [VerdictanClient]::Transport.SendAsync($req).GetAwaiter().GetResult()
            return [pscustomobject]@{
                Status = [int]$res.StatusCode
                Body = $res.Content.ReadAsStringAsync().GetAwaiter().GetResult()
            }
        } finally {
            $req.Dispose()
            if ($res) { $res.Dispose() }
        }
    }

    [object] Agents() { return $this.Request('GET', 'agents', $null) }
    [object] Gateways() { return $this.Request('GET', 'gateways', $null) }
    [object] Teams() { return $this.Request('GET', 'teams', $null) }
    [object] Policies() { return $this.Request('GET', 'policies', $null) }
    [object] Models() { return $this.Request('GET', 'models', $null) }
    [object] Chat([string] $body) { return $this.Request('POST', 'chat/completions', $body) }
    [object] Responses([string] $body) { return $this.Request('POST', 'responses', $body) }
}

function New-VerdictanClient {
    param([Parameter(Mandatory)][uri] $BaseUrl, [Parameter(Mandatory)][string] $Token)
    [VerdictanClient]::new($BaseUrl, $Token)
}
