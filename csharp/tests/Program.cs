using System.Globalization;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;
using RiceMath.Circuits;

namespace RiceMath.Circuits.Tests;

internal static class Program
{
    // Functions of the header that cannot be called from C#, each with its reason in csharp/README.md.
    private static readonly string[] NotCallable = Array.Empty<string>();

    private static readonly List<string> Failures = new();
    private static int checks;

    private static int Main()
    {
        var root = FindRoot();
        Run("coverage of the header", () => Coverage(root));
        Run("replay of tests/data", () => Replay(root));
        Run("errors", Errors);
        Run("4 threads", () => Threads(root));
        foreach (var failure in Failures)
        {
            Console.Error.WriteLine("FAIL " + failure);
        }

        Console.WriteLine($"{checks} checks, {Failures.Count} failures");
        return Failures.Count == 0 ? 0 : 1;
    }

    private static void Run(string name, Action test)
    {
        try
        {
            test();
            Console.WriteLine("ok   " + name);
        }
        catch (Exception e)
        {
            Failures.Add($"{name}: {e}");
        }
    }

    private static void Check(bool ok, string what)
    {
        checks++;
        if (!ok)
        {
            Failures.Add(what);
        }
    }

    private static string FindRoot()
    {
        foreach (var start in new[] { Directory.GetCurrentDirectory(), AppContext.BaseDirectory })
        {
            for (var dir = new DirectoryInfo(start); dir != null; dir = dir.Parent)
            {
                if (File.Exists(Path.Combine(dir.FullName, "capi", "include", "ricemath_circuits.h")))
                {
                    return dir.FullName;
                }
            }
        }

        throw new InvalidOperationException("The repository root was not found.");
    }

    private static string Pascal(string name) =>
        string.Concat(name.Split('_').Select(p => p.Length == 0 ? p : char.ToUpperInvariant(p[0]) + p[1..]));

    private static void Coverage(string root)
    {
        var header = File.ReadAllText(Path.Combine(root, "capi", "include", "ricemath_circuits.h"));
        var readme = File.ReadAllText(Path.Combine(root, "csharp", "README.md"));
        var names = Regex.Matches(header, @"^int32_t rm_circuits_(\w+)\(", RegexOptions.Multiline).Select(m => m.Groups[1].Value).ToList();
        Check(names.Count > 150, "the header lists more than 150 functions");
        var methods = typeof(Circuits).GetMethods(BindingFlags.Public | BindingFlags.Static).Select(m => m.Name).ToHashSet();
        foreach (var name in names)
        {
            if (name.EndsWith("_f32", StringComparison.Ordinal) || name.EndsWith("_ratio", StringComparison.Ordinal) || name.EndsWith("_i64", StringComparison.Ordinal))
            {
                Check(readme.Contains("Number types", StringComparison.Ordinal), "page explains number forms");
                continue;
            }
            var method = Pascal(name);
            if (NotCallable.Contains(name))
            {
                Check(readme.Contains(name, StringComparison.Ordinal), $"README names the reason for {name}");
            }
            else
            {
                Check(methods.Contains(method), $"no C# method {method}");
                Check(readme.Contains("`" + method + "`", StringComparison.Ordinal), $"README lists {method}");
            }
        }
    }

    private static List<string[]> Rows(string root)
    {
        var rows = new List<string[]>();
        foreach (var path in Directory.GetFiles(Path.Combine(root, "tests", "data"), "*.tsv").OrderBy(p => p, StringComparer.Ordinal))
        {
            foreach (var line in File.ReadAllLines(path))
            {
                if (line.Length > 0 && !line.StartsWith('#'))
                {
                    rows.Add(line.Split('\t'));
                }
            }
        }

        return rows;
    }

    private static double[] Nums(string text) =>
        text.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(x => double.Parse(x, CultureInfo.InvariantCulture)).ToArray();

    private static void Flat(object? value, List<double> into)
    {
        switch (value)
        {
            case null:
            case bool:
            case Enum:
                return;
            case double d:
                into.Add(d);
                return;
            case int or uint or ulong or ushort:
                into.Add(Convert.ToDouble(value, CultureInfo.InvariantCulture));
                return;
            case ITuple tuple:
                for (var i = 0; i < tuple.Length; i++)
                {
                    Flat(tuple[i], into);
                }

                return;
            case Array array:
                foreach (var item in array)
                {
                    Flat(item, into);
                }

                return;
            default:
                foreach (var property in value.GetType().GetProperties(BindingFlags.Public | BindingFlags.Instance))
                {
                    Flat(property.GetValue(value), into);
                }

                return;
        }
    }

    private static void Close(double got, double want, string what)
    {
        var scale = Math.Max(Math.Abs(want), 5e-324);
        Check(Math.Abs(got - want) <= 1e-12 * scale, $"{what}: got {got}, want {want}");
    }

    private static object ConvertArgument(Type type, double value) =>
        type.IsEnum ? Enum.ToObject(type, (int)value) : Convert.ChangeType(value, type, CultureInfo.InvariantCulture);

    private static void Replay(string root)
    {
        var replayed = 0;
        var rows = Rows(root);
        foreach (var row in rows.Where(r => r[0] == "fn"))
        {
            var method = typeof(Circuits).GetMethod(Pascal(row[1]), BindingFlags.Public | BindingFlags.Static);
            if (method == null)
            {
                continue;
            }

            var inputs = Nums(row[2]);
            var parameters = method.GetParameters();
            if (parameters.Length != inputs.Length || parameters.Any(p => p.ParameterType.IsByRefLike))
            {
                continue;
            }

            var args = parameters.Select((p, i) => ConvertArgument(p.ParameterType, inputs[i])).ToArray();
            var got = new List<double>();
            Flat(method.Invoke(null, args), got);
            var want = Nums(row[3]);
            Check(got.Count == want.Length, $"{row[1]}: output count {got.Count} and {want.Length}");
            for (var i = 0; i < Math.Min(got.Count, want.Length); i++)
            {
                Close(got[i], want[i], $"{row[1]} output {i}");
            }

            replayed++;
        }

        Check(replayed >= 100, $"replayed {replayed} rows, need 100");
        foreach (var row in rows.Where(r => r[0] == "exact"))
        {
            var (n, d) = Circuits.ParallelExact(row[1].Split(' ').Select(ulong.Parse).ToArray());
            Check(n == ulong.Parse(row[2]) && d == ulong.Parse(row[3]), "parallel_exact " + row[1]);
        }

        foreach (var row in rows.Where(r => r[0] == "slice" && (r[1] == "series" || r[1] == "parallel")))
        {
            var values = Nums(row[2]);
            var got = row[1] == "series" ? Circuits.Series(values) : Circuits.Parallel(values);
            Close(got, double.Parse(row[3], CultureInfo.InvariantCulture), "slice " + row[1]);
        }

        foreach (var row in rows.Where(r => r[0] == "divider"))
        {
            var (top, bottom) = Circuits.DividerBestPair(double.Parse(row[2], CultureInfo.InvariantCulture), Enum.Parse<ESeries>(row[1]), double.Parse(row[3], CultureInfo.InvariantCulture), double.Parse(row[4], CultureInfo.InvariantCulture));
            Check(top == double.Parse(row[5], CultureInfo.InvariantCulture) && bottom == double.Parse(row[6], CultureInfo.InvariantCulture), "divider " + row[2]);
        }
    }

    private static CircuitsException? Catch(Action action)
    {
        try
        {
            action();
        }
        catch (CircuitsException e)
        {
            return e;
        }

        return null;
    }

    private static void Errors()
    {
        var error = Catch(() => Circuits.RcCutoffHz(-1.0, 1e-7));
        Check(error is { Kind: CircuitsErrorKind.Invalid, Argument: "r" } && error.Reason.Length > 0, "rc_cutoff_hz rejects r");
        Check(Catch(() => Circuits.Parallel(ReadOnlySpan<double>.Empty)) != null, "empty parallel is rejected");
        error = Catch(() => Circuits.ResistorColorCode(4700.0, 5.0, 9));
        Check(error is { Kind: CircuitsErrorKind.Invalid, Argument: "bands" }, "bands 9 is rejected");
        Check(Catch(() => Circuits.ParallelExact(new ulong[] { 0, 1 })) != null, "zero in parallel_exact is rejected");
        Check(Catch(() => Circuits.Series(new[] { 1.0, double.NaN })) != null, "NaN is rejected");
        error = Catch(() => Circuits.RcCutoffHzPropagate(new[] { 1.0 }, new[] { 0.1 }));
        Check(error is { Kind: CircuitsErrorKind.Length }, "a group of the wrong size is a length error");
        error = Catch(() => Circuits.AdcVoltage(1000, 5.0, 8));
        Check(error != null, "a code that does not fit is rejected");
        var good = Circuits.RcCutoffHz(10000.0, 1e-8);
        Close(good, 1591.5494309189535, "rc_cutoff_hz after errors");
    }

    private static void Threads(string root)
    {
        _ = root;
        var failures = 0;
        var threads = Enumerable.Range(0, 4).Select(t => new Thread(() =>
        {
            for (var i = 1; i <= 2000; i++)
            {
                var r = 1000.0 * i;
                var f = Circuits.RcCutoffHz(r, 1e-8);
                if (Math.Abs(f - (1.0 / (2.0 * Math.PI * r * 1e-8))) > 1e-9 * f)
                {
                    Interlocked.Increment(ref failures);
                }

                if (Catch(() => Circuits.RcCutoffHz(-r, 1e-8)) == null)
                {
                    Interlocked.Increment(ref failures);
                }
            }
        })).ToList();
        threads.ForEach(t => t.Start());
        threads.ForEach(t => t.Join());
        Check(failures == 0, $"{failures} wrong results in 4 threads");
    }
}
