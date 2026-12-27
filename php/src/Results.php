<?php

declare(strict_types=1);

namespace RiceMath\Circuits;

/** A number with its standard deviation. */
final readonly class Measured
{
    public function __construct(public float $value, public float $stdDev)
    {
    }
}

/** A result with its standard deviation and a warning. */
final readonly class Uncertain
{
    public function __construct(public float $value, public float $stdDev, public Warning $warning)
    {
    }
}

/** An uncertain result (or a list of them) and the gradient (or the Jacobian, row by row). */
final readonly class Propagated
{
    /**
     * @param Uncertain|list<Uncertain> $result
     * @param list<float> $gradient
     */
    public function __construct(public Uncertain|array $result, public array $gradient)
    {
    }
}

/** Two parts: the top and bottom resistor, or the resistor and capacitor, or the two 555 resistors. */
final readonly class PartPair
{
    public function __construct(public float $first, public float $second)
    {
    }
}

/** An exact fraction. The parts are unsigned 64-bit numbers written in decimal. */
final readonly class Fraction
{
    public function __construct(public string $numerator, public string $denominator)
    {
    }
}

/** The result of a 555 timer in astable mode. */
final readonly class Astable555
{
    public function __construct(
        public float $timeHighS,
        public float $timeLowS,
        public float $periodS,
        public float $frequencyHz,
        public float $duty,
    ) {
    }
}

/** The resistor for an LED, chosen from a series. */
final readonly class LedResistorChoice
{
    public function __construct(
        public float $exactOhm,
        public float $resistorOhm,
        public float $realCurrentA,
        public float $resistorPowerW,
        public float $ledPowerW,
        public float $supplyPowerW,
        public float $efficiency,
    ) {
    }
}

/** The two resistors of a voltage divider, chosen from a series. */
final readonly class DividerChoice
{
    public function __construct(
        public float $rTop,
        public float $rBottom,
        public float $realVOut,
        public float $errorPercent,
        public float $currentA,
        public float $powerTopW,
        public float $powerBottomW,
        public float $sourceResistanceOhm,
    ) {
    }
}

/** The voltage drop of a wire. */
final readonly class WireVoltageDrop
{
    public function __construct(
        public float $resistanceOhm,
        public float $dropV,
        public float $dropPercent,
        public float $loadVoltageV,
        public float $lossW,
    ) {
    }
}

/** A complex impedance. */
final readonly class Impedance
{
    public function __construct(
        public float $real,
        public float $imag,
        public float $magnitude,
        public float $phaseRad,
    ) {
    }
}

/** The best resistor or pair of resistors for a value. */
final readonly class ResistorPair
{
    public function __construct(
        public PairKind $kind,
        public float $first,
        public float $second,
        public float $value,
    ) {
    }
}

/** The value of a resistor read from its colour bands. */
final readonly class ResistorColors
{
    public function __construct(
        public float $value,
        public float $tolerancePercent,
        public ?float $tempCoeffPpm,
    ) {
    }
}
