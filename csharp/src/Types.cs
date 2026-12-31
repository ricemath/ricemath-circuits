using System.Runtime.InteropServices;

namespace RiceMath.Circuits;

/// <summary>An E series of preferred values.</summary>
public enum ESeries
{
    /// <summary>E3.</summary>
    E3 = 0,

    /// <summary>E6.</summary>
    E6 = 1,

    /// <summary>E12.</summary>
    E12 = 2,

    /// <summary>E24.</summary>
    E24 = 3,

    /// <summary>E48.</summary>
    E48 = 4,

    /// <summary>E96.</summary>
    E96 = 5,

    /// <summary>E192.</summary>
    E192 = 6,
}

/// <summary>A colour of a resistor band.</summary>
public enum ResistorColor
{
    /// <summary>Black.</summary>
    Black = 0,

    /// <summary>Brown.</summary>
    Brown = 1,

    /// <summary>Red.</summary>
    Red = 2,

    /// <summary>Orange.</summary>
    Orange = 3,

    /// <summary>Yellow.</summary>
    Yellow = 4,

    /// <summary>Green.</summary>
    Green = 5,

    /// <summary>Blue.</summary>
    Blue = 6,

    /// <summary>Violet.</summary>
    Violet = 7,

    /// <summary>Grey.</summary>
    Grey = 8,

    /// <summary>White.</summary>
    White = 9,

    /// <summary>Gold.</summary>
    Gold = 10,

    /// <summary>Silver.</summary>
    Silver = 11,

    /// <summary>No band.</summary>
    None = 12,
}

/// <summary>The warning of an uncertain result.</summary>
public enum UncertaintyWarning
{
    /// <summary>No warning.</summary>
    None = 0,

    /// <summary>The input is near a limit of the valid range.</summary>
    NearLimit = 1,

    /// <summary>The input is outside the range of the calibration.</summary>
    OutsideCalibration = 2,
}

/// <summary>The kind of a resistor result.</summary>
public enum PairKind
{
    /// <summary>One part.</summary>
    Single = 0,

    /// <summary>Two parts in series.</summary>
    Series = 1,

    /// <summary>Two parts in parallel.</summary>
    Parallel = 2,
}

/// <summary>The kind of an error of the C library.</summary>
public enum CircuitsErrorKind
{
    /// <summary>A value is outside its range, or a name is not known.</summary>
    Invalid = 1,

    /// <summary>A list has the wrong size.</summary>
    Length = 2,

    /// <summary>A number does not fit.</summary>
    Overflow = 3,

    /// <summary>A required pointer was null.</summary>
    Null = 4,

    /// <summary>A fault of the library.</summary>
    Internal = 5,
}

/// <summary>A value with its standard deviation.</summary>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct Measured(double Value, double StdDev);

/// <summary>A result with its standard deviation and a warning.</summary>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct Uncertain(double Value, double StdDev, UncertaintyWarning Warning);

/// <summary>The result of an astable 555 timer.</summary>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct Astable555(double TimeHighS, double TimeLowS, double PeriodS, double FrequencyHz, double Duty);

/// <summary>The answer of the divider search with standard resistor values.</summary>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct DividerChoice(double RTop, double RBottom, double RealVOut, double ErrorPercent, double CurrentA, double PowerTopW, double PowerBottomW, double SourceResistanceOhm);

/// <summary>The answer of LedResistorFromESeries.</summary>
/// <param name="ExactOhm">The exact resistance in ohm.</param>
/// <param name="ResistorOhm">The standard resistance that was chosen, in ohm.</param>
/// <param name="RealCurrentA">The current with the chosen resistor, in ampere.</param>
/// <param name="ResistorPowerW">The power in the resistor, in watt.</param>
/// <param name="LedPowerW">The power in the LED, in watt.</param>
/// <param name="SupplyPowerW">The power from the supply, in watt.</param>
/// <param name="Efficiency">The share of the supply power that the LED uses.</param>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct LedResistorChoice(double ExactOhm, double ResistorOhm, double RealCurrentA, double ResistorPowerW, double LedPowerW, double SupplyPowerW, double Efficiency);

/// <summary>The answer of WireVoltageDrop.</summary>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct WireVoltageDrop(double ResistanceOhm, double DropV, double DropPercent, double LoadVoltageV, double LossW);

/// <summary>A complex impedance.</summary>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct Impedance(double Real, double Imag, double Magnitude, double PhaseRad);

/// <summary>The best one or two parts for a resistor value.</summary>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct ResistorPair(PairKind Kind, double First, double Second, double Value);

/// <summary>The value read from resistor bands.</summary>
public readonly record struct ResistorColors(double Value, double TolerancePercent, double? TempCoeffPpm);

[StructLayout(LayoutKind.Sequential)]
internal struct NativeResistorColors
{
    public double Value;
    public double TolerancePercent;
    public int HasTempCoeff;
    public double TempCoeffPpm;

    public readonly ResistorColors ToPublic() =>
        new(Value, TolerancePercent, HasTempCoeff != 0 ? TempCoeffPpm : null);
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct NativeDetail
{
    public int Kind;
    public fixed byte Argument[32];
    public fixed byte Reason[96];
}

/// <summary>An error of the C library: the kind, the name of the argument and the reason.</summary>
public sealed class CircuitsException : Exception
{
    /// <summary>Creates an error.</summary>
    public CircuitsException(CircuitsErrorKind kind, string argument, string reason)
        : base($"{kind}: {argument}: {reason}")
    {
        Kind = kind;
        Argument = argument;
        Reason = reason;
    }

    /// <summary>Creates an error that wraps a cause.</summary>
    public CircuitsException(CircuitsErrorKind kind, string argument, string reason, Exception inner)
        : base($"{kind}: {argument}: {reason}", inner)
    {
        Kind = kind;
        Argument = argument;
        Reason = reason;
    }

    /// <summary>The kind of the error.</summary>
    public CircuitsErrorKind Kind { get; }

    /// <summary>The name of the argument that was rejected.</summary>
    public string Argument { get; }

    /// <summary>The rule, in plain words.</summary>
    public string Reason { get; }
}
