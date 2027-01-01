//! The example of docs/guide/numbers-with-an-uncertainty.md: two 5 percent resistors in parallel.
use ricemath_circuits::{parallel, parallel_u, tolerance};

fn main() -> Result<(), Box<dyn core::error::Error>> {
    use std::io::Write;
    let mut stdout = std::io::stdout().lock();
    let r1 = tolerance(1000.0, 5.0)?;
    let r2 = tolerance(2200.0, 5.0)?;
    let plain = parallel(&[1000.0, 2200.0])?;
    let uncertain = parallel_u(&[r1, r2])?;
    writeln!(stdout, "{plain:.3}")?;
    writeln!(
        stdout,
        "{:.3} +/- {:.3}",
        uncertain.value, uncertain.std_dev
    )?;
    Ok(())
}
