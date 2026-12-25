package Math::RiceMath::Circuits::Error;

use strict;
use warnings;

our $VERSION = '0.1.0';

use overload
    q{""}    => \&as_string,
    'bool'   => sub { return 1 },
    fallback => 1;

sub throw {
    my ( $class, %field ) = @_;
    my $self = bless {
        kind   => $field{kind}   // 'internal',
        name   => $field{name}   // q{},
        reason => $field{reason} // q{},
    }, $class;
    die $self;
}

sub kind {
    my ($self) = @_;
    return $self->{kind};
}

sub name {
    my ($self) = @_;
    return $self->{name};
}

sub reason {
    my ($self) = @_;
    return $self->{reason};
}

sub as_string {
    my ($self) = @_;
    my $where = length $self->{name} ? "$self->{name}: " : q{};
    return "$self->{kind}: $where$self->{reason}";
}

1;

__END__

=head1 NAME

Math::RiceMath::Circuits::Error - the exception of the circuits library

=head1 SYNOPSIS

    use Math::RiceMath::Circuits qw(rc_cutoff_hz);
    use Scalar::Util qw(blessed);

    my $f = eval { rc_cutoff_hz( -1, 1e-8 ) };
    if ( blessed $@ && $@->isa('Math::RiceMath::Circuits::Error') ) {
        print $@->kind, ' ', $@->name, ' ', $@->reason, "\n";
    }

=head1 DESCRIPTION

A function that rejects an input dies with an object of this class. The object
turns into the text C<kind: name: reason> when it is printed.

=head1 METHODS

=head2 kind

C<invalid> (a value outside its range or an unknown name), C<length> (a list of
the wrong size), C<overflow> (a number does not fit), C<null> or C<internal>.

=head2 name

The name of the argument that the library rejected.

=head2 reason

The rule, in plain words.

=head2 throw

Class method. C<< Math::RiceMath::Circuits::Error->throw( kind => ..., name => ..., reason => ... ) >> dies with a new object.

=head2 as_string

The text C<kind: name: reason>.

=head1 LICENSE

MIT OR Apache-2.0.

=cut
