use strict;
use warnings;
use lib 'perl';
use Verdictan;

my $api = Verdictan->new($ARGV[0], 'control');
my $gateway = Verdictan->new($ARGV[1], 'application');
for my $r ($api->agents, $api->gateways, $api->teams, $api->policies, $gateway->models,
           $gateway->chat($ARGV[2]), $gateway->responses($ARGV[2]), $api->request('GET', 'agents?limit=1')) {
    print "$r->{status} $r->{body}\n";
}
