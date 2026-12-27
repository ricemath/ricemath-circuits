Imports System.Globalization
Imports System.IO
Imports System.Reflection
Imports System.Text.RegularExpressions
Imports RiceMath.Circuits

' Test program in Visual Basic: one function of each form of the C# class.
' It uses no test package. The replay rows are the rows that the C# tests replay.
Module Program
    Private ReadOnly Failures As New List(Of String)
    Private Checks As Integer

    Function Main() As Integer
        Dim root As String = FindRoot()
        Run("numbers only", Sub() Numbers(root))
        Run("array", Sub() ArrayForm(root))
        Run("structure", Sub() StructureForm(root))
        Run("measured number", Sub() MeasuredForm(root))
        Run("rejected input", AddressOf Errors)
        Run("functions of the page", Sub() PageNames(root))
        For Each failure As String In Failures
            Console.Error.WriteLine("FAIL " & failure)
        Next
        Console.WriteLine($"{Checks} checks, {Failures.Count} failures")
        Return If(Failures.Count = 0, 0, 1)
    End Function

    Private Sub Run(name As String, test As Action)
        Try
            test()
            Console.WriteLine("ok   " & name)
        Catch ex As Exception
            Failures.Add(name & ": " & ex.ToString())
        End Try
    End Sub

    Private Sub Check(ok As Boolean, what As String)
        Checks += 1
        If Not ok Then Failures.Add(what)
    End Sub

    Private Function FindRoot() As String
        For Each start As String In New String() {Directory.GetCurrentDirectory(), AppContext.BaseDirectory}
            Dim dir As DirectoryInfo = New DirectoryInfo(start)
            While dir IsNot Nothing
                If File.Exists(Path.Combine(dir.FullName, "capi", "include", "ricemath_circuits.h")) Then Return dir.FullName
                dir = dir.Parent
            End While
        Next
        Throw New InvalidOperationException("The repository root was not found.")
    End Function

    Private Function Rows(root As String, kind As String, Optional name As String = Nothing) As List(Of String())
        Dim result As New List(Of String())
        Dim paths As String() = Directory.GetFiles(Path.Combine(root, "tests", "data"), "*.tsv")
        Array.Sort(paths, StringComparer.Ordinal)
        For Each path As String In paths
            For Each line As String In File.ReadAllLines(path)
                If line.Length > 0 AndAlso Not line.StartsWith("#"c) Then
                    Dim cells As String() = line.Split(ControlChars.Tab)
                    If cells(0) = kind AndAlso (name Is Nothing OrElse cells(1) = name) Then result.Add(cells)
                End If
            Next
        Next
        Return result
    End Function

    Private Function Nums(text As String) As Double()
        Dim parts As String() = text.Split(New Char() {" "c}, StringSplitOptions.RemoveEmptyEntries)
        Return Array.ConvertAll(parts, Function(x) Double.Parse(x, CultureInfo.InvariantCulture))
    End Function

    ' The tolerance of the C# tests: 1e-12 of the wanted value.
    Private Sub Close(got As Double, want As Double, what As String)
        Dim scale As Double = Math.Max(Math.Abs(want), 5.0E-324)
        Check(Math.Abs(got - want) <= 1.0E-12 * scale, $"{what}: got {got}, want {want}")
    End Sub

    Private Sub Numbers(root As String)
        Dim data As List(Of String()) = Rows(root, "fn", "rc_cutoff_hz")
        Check(data.Count > 0, "rows of rc_cutoff_hz")
        For Each row As String() In data
            Dim input As Double() = Nums(row(2))
            Close(Circuits.RcCutoffHz(input(0), input(1)), Nums(row(3))(0), "rc_cutoff_hz")
        Next
    End Sub

    Private Sub ArrayForm(root As String)
        Dim count As Integer = 0
        For Each row As String() In Rows(root, "slice")
            If row(1) = "series" Then
                Close(Circuits.Series(Nums(row(2))), Double.Parse(row(3), CultureInfo.InvariantCulture), "series")
                count += 1
            ElseIf row(1) = "parallel" Then
                Close(Circuits.Parallel(Nums(row(2))), Double.Parse(row(3), CultureInfo.InvariantCulture), "parallel")
                count += 1
            End If
        Next
        Check(count > 0, "rows of series and parallel")
    End Sub

    Private Sub StructureForm(root As String)
        Dim data As List(Of String()) = Rows(root, "fn", "timer_555_astable")
        Check(data.Count > 0, "rows of timer_555_astable")
        For Each row As String() In data
            Dim input As Double() = Nums(row(2))
            Dim want As Double() = Nums(row(3))
            Dim got As Astable555 = Circuits.Timer555Astable(input(0), input(1), input(2))
            Close(got.TimeHighS, want(0), "time high")
            Close(got.TimeLowS, want(1), "time low")
            Close(got.PeriodS, want(2), "period")
            Close(got.FrequencyHz, want(3), "frequency")
            Close(got.Duty, want(4), "duty")
        Next
    End Sub

    ' A result with a standard deviation: the value is the plain result, and the
    ' standard deviation comes from the gradient of the same row (independent inputs).
    Private Sub MeasuredForm(root As String)
        Dim data As List(Of String()) = Rows(root, "fn", "bandwidth_hz")
        Check(data.Count > 0, "rows of bandwidth_hz")
        For Each row As String() In data
            Dim input As Double() = Nums(row(2))
            Dim gradient As Double() = Nums(row(4))
            Dim sa As Double = Math.Abs(input(0)) * 0.01
            Dim sb As Double = Math.Abs(input(1)) * 0.02
            Dim got As Uncertain = Circuits.BandwidthHzU(New Measured(input(0), sa), New Measured(input(1), sb))
            Close(got.Value, Nums(row(3))(0), "bandwidth_hz value")
            Dim spread As Double = Math.Sqrt((gradient(0) * sa) ^ 2 + (gradient(1) * sb) ^ 2)
            Check(Math.Abs(got.StdDev - spread) <= 1.0E-9 * spread, $"bandwidth_hz stddev: got {got.StdDev}, want {spread}")
        Next
    End Sub

    Private Function Caught(action As Action) As CircuitsException
        Try
            action()
        Catch ex As CircuitsException
            Return ex
        End Try
        Return Nothing
    End Function

    Private Sub Errors()
        Dim ex As CircuitsException = Caught(Sub() Circuits.RcCutoffHz(-1.0, 0.0000001))
        Check(ex IsNot Nothing, "rc_cutoff_hz rejects r")
        If ex IsNot Nothing Then
            Check(ex.Kind = CircuitsErrorKind.Invalid, "the kind is Invalid")
            Check(ex.Argument = "r", "the field is r")
            Check(ex.Reason.Length > 0, "the reason is not empty")
        End If
        Close(Circuits.RcCutoffHz(10000.0, 0.00000001), 1591.5494309189535, "rc_cutoff_hz after the error")
    End Sub

    Private Sub PageNames(root As String)
        Dim page As String = File.ReadAllText(Path.Combine(root, "vb", "README.md"))
        Dim methods As New HashSet(Of String)
        For Each m As MethodInfo In GetType(Circuits).GetMethods(BindingFlags.Public Or BindingFlags.Static)
            methods.Add(m.Name)
        Next
        Dim count As Integer = 0
        For Each line As String In page.Split(ControlChars.Lf)
            Dim found As Match = Regex.Match(line, "^\| `(\w+)` \|")
            If found.Success Then
                count += 1
                Check(methods.Contains(found.Groups(1).Value), "the page names " & found.Groups(1).Value & ", not in the assembly")
            End If
        Next
        Check(count > 150, $"the page lists {count} functions")
        Check(Not page.Contains("package: in preparation"), "the page is still in preparation")
    End Sub
End Module
