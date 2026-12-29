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
    PREREQ_PM => { 'HTTP::Tiny' => '0.056', 'IO::Socket::SSL' => '1.56', 'Net::SSLeay' => '1.49' },
);
