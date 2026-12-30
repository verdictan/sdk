use strict;
use warnings;
use ExtUtils::MakeMaker;

WriteMakefile(
    NAME => 'Verdictan',
    VERSION_FROM => 'Verdictan.pm',
    AUTHOR => 'Verdictan',
    LICENSE => "mit",
    ABSTRACT => 'Verdictan gateway and control-plane API client',
    PM => { 'Verdictan.pm' => '$(INST_LIB)/Verdictan.pm' },
    META_MERGE => {
        'meta-spec' => { version => 2 },
        resources => {
            homepage => 'https://verdictan.com/docs/api/',
            repository => { type => 'git', url => 'https://github.com/verdictan/sdk.git',
                            web => 'https://github.com/verdictan/sdk/tree/main/perl' },
            bugtracker => { web => 'https://github.com/verdictan/sdk/issues' },
        },
    },
    PREREQ_PM => { 'HTTP::Tiny' => '0.056', 'IO::Socket::SSL' => '1.56', 'Net::SSLeay' => '1.49' },
);
