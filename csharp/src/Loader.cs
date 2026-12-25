using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;

namespace RiceMath.Circuits;

internal static unsafe class Loader
{
    internal const string LibraryName = "ricemath_circuits_capi";
    internal const string Variable = "RICEMATH_CIRCUITS_LIB";
    private static readonly object Gate = new();
    private static bool registered;

    internal static string FileName =>
        OperatingSystem.IsWindows() ? "ricemath_circuits_capi.dll" :
        OperatingSystem.IsMacOS() ? "libricemath_circuits_capi.dylib" : "libricemath_circuits_capi.so";

    internal static void Register()
    {
        lock (Gate)
        {
            if (registered)
            {
                return;
            }

            registered = true;
            NativeLibrary.SetDllImportResolver(typeof(Loader).Assembly, Resolve);
        }
    }

    internal static CircuitsException Error(int status, in NativeDetail detail)
    {
        var kind = status is >= 1 and <= 5 ? (CircuitsErrorKind)status : CircuitsErrorKind.Internal;
        string argument;
        string reason;
        fixed (byte* a = detail.Argument)
        fixed (byte* r = detail.Reason)
        {
            argument = Text(a, 32);
            reason = Text(r, 96);
        }

        return new CircuitsException(kind, argument, reason);
    }

    private static string Text(byte* p, int max)
    {
        var n = 0;
        while (n < max && p[n] != 0)
        {
            n++;
        }

        return Encoding.UTF8.GetString(p, n);
    }

    private static IntPtr Resolve(string name, Assembly assembly, DllImportSearchPath? path)
    {
        if (name != LibraryName)
        {
            return IntPtr.Zero;
        }

        var fromVariable = Environment.GetEnvironmentVariable(Variable);
        if (!string.IsNullOrEmpty(fromVariable))
        {
            if (NativeLibrary.TryLoad(fromVariable, out var handle))
            {
                return handle;
            }

            throw new DllNotFoundException($"{Variable} is set to '{fromVariable}', but that file cannot be loaded. Expected file name: {FileName}.");
        }

        var rid = RuntimeInformation.RuntimeIdentifier;
        string[] candidates =
        {
            Path.Combine(AppContext.BaseDirectory, FileName),
            Path.Combine(AppContext.BaseDirectory, "runtimes", rid, "native", FileName),
            Path.Combine(Path.GetDirectoryName(assembly.Location) ?? ".", FileName),
        };
        foreach (var candidate in candidates)
        {
            if (File.Exists(candidate) && NativeLibrary.TryLoad(candidate, out var handle))
            {
                return handle;
            }
        }

        if (NativeLibrary.TryLoad(FileName, assembly, path, out var system))
        {
            return system;
        }

        throw new DllNotFoundException($"The C library was not found. Set the environment variable {Variable} to the path of {FileName}, or put {FileName} next to the application.");
    }
}
