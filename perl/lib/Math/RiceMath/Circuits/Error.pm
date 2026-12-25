package Math::RiceMath::Circuits::Error;

use strict;
use warnings;

our $VERSION = '0.1.0';

use overload
    '""'     => \&message,
    'bool'   => sub { return 1 },
    fallback => 1;

my @KINDS = ( undef, 'invalid', 'length', 'overflow', 'null', 'internal' );

sub new {
    my ( $class, %field ) = @_;
    my $self = { kind => $field{kind}, name => $field{name}, reason => $field{reason} };
    return bless $self, $class;
}

sub from_status {
    my ( $class, $status, $name, $reason ) = @_;
    my $kind = ( $status > 0 && $status < @KINDS ) ? $KINDS[$status] : 'internal';
    return $class->new( kind => $kind, name => $name, reason => $reason );
}

sub throw {
    my ( $class, @args ) = @_;
    die $class->from_status(@args);
}

sub kind   { return $_[0]{kind} }
sub name   { return $_[0]{name} }
sub reason { return $_[0]{reason} }

sub message {
    my ($self) = @_;
    return $self->{name} ne q{}
        ? "$self->{kind}: $self->{name}: $self->{reason}"
        : "$self->{kind}: $self->{reason}";
}

1;

__END__

=head1 NAME

Math::RiceMath::Circuits::Error - the error object of Math::RiceMath::Circuits

=head1 SYNOPSIS

    use Math::RiceMath::Circuits qw(rc_cutoff_hz);
    my $hz = eval { rc_cutoff_hz( -1.0, 1e-7 ) };
    if ( my $error = $@ ) {
        printf "%s %s %s\n", $error->kind, $error->name, $error->reason;
    }

=head1 DESCRIPTION

A function of the library dies with an object of this class when it rejects an input.
The object turns into text ("kind: name: reason") when you print it.

=head1 METHODS

=head2 kind

The kind of the error: C<invalid>, C<length>, C<overflow>, C<null> or C<internal>.

=head2 name

The name of the argument that the library rejected. The name is empty when no argument is to blame.

=head2 reason

A short plain sentence that gives the rule that the input broke.

=head2 message

The text "kind: name: reason".

=head2 new

Builds an error from the fields C<kind>, C<name> and C<reason>.

=head2 from_status

Builds an error from a status number of the C library, an argument name and a reason.

=head2 throw

Dies with the error that C<from_status> builds.

=cut
