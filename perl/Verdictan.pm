package Verdictan;
use strict;
use warnings;
use HTTP::Tiny;
our $VERSION = "0.1.0";

sub new {
    my ($class, $base, $token) = @_;
    $base =~ s{(?:/v1)?/?$}{};
    die "Invalid Verdictan URL" unless $base =~ m{^https?://[^/?#@\s]+$};
    return bless {
        base => "$base/v1/",
        http => HTTP::Tiny->new(verify_SSL => 1, max_redirect => 0, timeout => 60,
            default_headers => { authorization => "Bearer $token", accept => "application/json" })
    }, $class;
}

sub request {
    my ($self, $method, $path, $body) = @_;
    my $options = defined $body ?
        { content => $body, headers => { 'content-type' => 'application/json' } } : {};
    my $result = $self->{http}->request($method, $self->{base} . $path, $options);
    die $result->{content} if $result->{status} == 599 && $result->{reason} eq 'Internal Exception';
    return { status => $result->{status}, body => $result->{content} // q{} };
}

sub agents { shift->request('GET', 'agents') }
sub gateways { shift->request('GET', 'gateways') }
sub teams { shift->request('GET', 'teams') }
sub policies { shift->request('GET', 'policies') }
sub models { shift->request('GET', 'models') }
sub chat { shift->request('POST', 'chat/completions', @_) }
sub responses { shift->request('POST', 'responses', @_) }
1;

=head1 NAME

Verdictan - Perl client for the Verdictan gateway and control-plane API

=head1 SYNOPSIS

    use Verdictan;
    my $api = Verdictan->new($ENV{VERDICTAN_API_URL}, $ENV{VERDICTAN_API_TOKEN});
    my $agents = $api->agents();

=head1 DESCRIPTION

Use the L<Verdictan|https://verdictan.com/> control-plane API to list agents,
gateways, teams and policies. Use a separate gateway client to list models
and send requests.

See the L<API documentation|https://verdictan.com/docs/api/> and the
L<gateway setup guide|https://verdictan.com/docs/connect-your-application/>.

=cut
