package Math::RiceMath::Circuits::Measured;

use strict;
use warnings;
use FFI::Platypus::Record;

our $VERSION = '0.1.0';

record_layout_1( double => 'value', double => 'std_dev' );

1;

__END__

=head1 NAME

Math::RiceMath::Circuits::Measured - a measured number passed to the C library

=head1 DESCRIPTION

Internal record of a value and its standard deviation (the C type
C<rm_circuits_measured_t>). The functions build it from a pair
C<[ $value, $std_dev ]>; you do not use this class.

=cut
