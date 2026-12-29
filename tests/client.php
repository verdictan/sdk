<?php
require __DIR__ . '/../php/src/Client.php';
use Verdictan\Client;

$api = new Client($argv[1], 'control');
$gateway = new Client($argv[2], 'application');
foreach ([$api->agents(), $api->gateways(), $api->teams(), $api->policies(),
          $gateway->models(), $gateway->chat($argv[3]), $gateway->responses($argv[3]),
          $api->request('GET', 'agents?limit=1')] as $r) {
    echo $r['status'], ' ', $r['body'], PHP_EOL;
}
