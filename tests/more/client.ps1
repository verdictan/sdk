$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/../../powershell/Verdictan.psd1"
$api = New-VerdictanClient $args[0] 'control'
$gateway = New-VerdictanClient $args[1] 'application'
foreach ($r in @($api.Agents(), $api.Gateways(), $api.Teams(), $api.Policies(),
    $gateway.Models(), $gateway.Chat($args[2]), $gateway.Responses($args[2]),
    $api.Request('GET', 'agents?limit=1', $null))) {
    "$($r.Status) $($r.Body)"
}
