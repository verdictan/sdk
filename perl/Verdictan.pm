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
