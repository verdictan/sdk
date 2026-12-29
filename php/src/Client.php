<?php
declare(strict_types=1);

namespace Verdictan;

final readonly class Client
{
    private string $base;

    public function __construct(string $url, #[\SensitiveParameter] private string $token)
    {
        if (!preg_match('~^https?://[^/@?#\s\\\\]+(?:/v1)?/?$~D', $url)
            || !filter_var($url, FILTER_VALIDATE_URL) || !preg_match('/^[!-~]+$/D', $token)) {
            throw new \InvalidArgumentException('Invalid Verdictan URL or token');
        }
        $this->base = preg_replace('~(?:/v1)?/?$~D', '', $url) . '/v1/';
    }

    /** @return array{status:int, body:string} */
    public function request(string $method, string $path, ?string $body = null): array
    {
        if (!preg_match('/^[A-Z]+$/D', $method)) {
            throw new \InvalidArgumentException('Invalid HTTP method');
        }
        $curl = curl_init($this->base . $path);
        $headers = ['Authorization: Bearer ' . $this->token, 'Accept: application/json'];
        if ($body !== null) {
            $headers[] = 'Content-Type: application/json';
            curl_setopt($curl, CURLOPT_POSTFIELDS, $body);
        }
        curl_setopt_array($curl, [
            CURLOPT_CUSTOMREQUEST => $method,
            CURLOPT_HTTPHEADER => $headers,
            CURLOPT_TIMEOUT => 60,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_FOLLOWLOCATION => false,
        ]);
        $result = curl_exec($curl);
        if ($result === false) {
            throw new \RuntimeException(curl_error($curl), curl_errno($curl));
        }
        return ['status' => curl_getinfo($curl, CURLINFO_RESPONSE_CODE), 'body' => $result];
    }

    public function agents(): array
    {
        return $this->request('GET', 'agents');
    }

    public function gateways(): array
    {
        return $this->request('GET', 'gateways');
    }

    public function teams(): array
    {
        return $this->request('GET', 'teams');
    }

    public function policies(): array
    {
        return $this->request('GET', 'policies');
    }

    public function models(): array
    {
        return $this->request('GET', 'models');
    }

    public function chat(string $body): array
    {
        return $this->request('POST', 'chat/completions', $body);
    }

    public function responses(string $body): array
    {
        return $this->request('POST', 'responses', $body);
    }
}
