Imports RiceMath.Circuits

Module Program
    Sub Main()
        Console.WriteLine(Circuits.RcCutoffHz(10000.0, 0.00000001))
        Console.WriteLine(String.Join(", ", Circuits.ResistorColorCode(4700.0, 5.0, 4)))
        Console.WriteLine(Circuits.BandwidthHzU(New Measured(1000.0, 10.0), New Measured(5.0, 0.1)))
        Console.WriteLine(Circuits.NearestESeries(4800.0, ESeries.E12))
        Try
            Circuits.RcCutoffHz(-1.0, 0.00000001)
        Catch ex As CircuitsException
            Console.WriteLine($"{ex.Kind} {ex.Argument} {ex.Reason}")
        End Try
    End Sub
End Module
