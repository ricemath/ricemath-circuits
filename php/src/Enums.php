<?php

declare(strict_types=1);

namespace RiceMath\Circuits;

/** The kind of an error. */
enum ErrorKind: int
{
    case Ok = 0;
    case Invalid = 1;
    case Length = 2;
    case Overflow = 3;
    case Null = 4;
    case Internal = 5;
    /** The C library could not be loaded. */
    case Library = 100;
}

/** A standard series of resistor values. */
enum ESeries: int
{
    case E3 = 0;
    case E6 = 1;
    case E12 = 2;
    case E24 = 3;
    case E48 = 4;
    case E96 = 5;
    case E192 = 6;

    /** Return the series that has this name, for example "E12". */
    public static function fromName(string $name): self
    {
        foreach (self::cases() as $case) {
            if ($case->name === $name) {
                return $case;
            }
        }
        throw new CircuitsException(ErrorKind::Invalid, 'series', 'unknown series ' . $name);
    }
}

/** A colour of a resistor band. */
enum Color: int
{
    case Black = 0;
    case Brown = 1;
    case Red = 2;
    case Orange = 3;
    case Yellow = 4;
    case Green = 5;
    case Blue = 6;
    case Violet = 7;
    case Grey = 8;
    case White = 9;
    case Gold = 10;
    case Silver = 11;
    case None = 12;

    /** Return the colour that has this name, for example "red". */
    public static function fromName(string $name): self
    {
        foreach (self::cases() as $case) {
            if (strcasecmp($case->name, $name) === 0) {
                return $case;
            }
        }
        throw new CircuitsException(ErrorKind::Invalid, 'bands', 'unknown colour ' . $name);
    }
}

/** The warning about the spread of a result. */
enum Warning: int
{
    case None = 0;
    case NearLimit = 1;
    case OutsideCalibration = 2;
}

/** The kind of a best pair of resistors. */
enum PairKind: int
{
    case Single = 0;
    case Series = 1;
    case Parallel = 2;
}
