package Math::RiceMath::Circuits::Error;

use strict;
use warnings;

use overload '""' => \&message, 'bool' => sub { 1 }, fallback => 1;

our $VERSION = '0.001';
our %KINDS = ( 1 => 'invalid', 2 => 'length', 3 => 'overflow', 4 => 'null', 5 => 'internal' );

sub new {
    my ( $class, %field ) = @_;
    return bless { kind => $field{kind}, name => $field{name} // q{}, reason => $field{reason} // q{} }, $class;
}

sub kind    { my ($self) = @_; return $self->{kind} }
sub name    { my ($self) = @_; return $self->{name} }
sub reason  { my ($self) = @_; return $self->{reason} }
sub message { my ($self) = @_; return "$self->{kind}: $self->{name}: $self->{reason}\n" }

1;

__END__

=head1 NAME

Math::RiceMath::Circuits::Error - the error object of the circuit functions

=head1 DESCRIPTION

A function that refuses its input dies with this object.
Its text form is C<kind: name: reason>.

=head1 METHODS

=over 4

=item B<kind>

One of C<invalid>, C<length>, C<overflow>, C<null> or C<internal>.

=item B<name>

The name of the argument that the library refused.

=item B<reason>

A short text.

=item B<message>

The text form.

=back

=head1 LICENSE

MIT OR Apache-2.0.

=cut
