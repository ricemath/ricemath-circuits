//! The examples of docs/guide/numbers-with-an-uncertainty.md: a warning, an unavailable output, linked inputs.
use ricemath_circuits::{
    Color, Measured, ohms_law_voltage_propagate, ohms_law_voltage_u, resistor_color_code_u,
};

fn main() -> Result<(), Box<dyn core::error::Error>> {
    use std::io::Write;
    let mut stdout = std::io::stdout().lock();
    let warn = ohms_law_voltage_u(Measured::exact(0.02), Measured::new(10.0, 6.0)?)?;
    let flag = warn.warning.ok_or("expected a warning")?;
    writeln!(
        stdout,
        "{:.2} +/- {:.2} (warning: {flag})",
        warn.value, warn.std_dev
    )?;
    let mut bands = [Color::Black; 4];
    let part = Measured::new(4700.0, 200.0)?;
    let refused = resistor_color_code_u(part, 5.0, 4, &mut bands)
        .err()
        .ok_or("expected an unavailable output")?;
    writeln!(stdout, "{refused}")?;
    let apart = ohms_law_voltage_propagate(&[0.02, 100.0], &[0.001, 5.0], None)?;
    writeln!(stdout, "{:.4}", apart.output.std_dev)?;
    let linked = [[1.0, 1.0], [1.0, 1.0]];
    let both = ohms_law_voltage_propagate(&[0.02, 100.0], &[0.001, 5.0], Some(&linked))?;
    writeln!(stdout, "{:.4}", both.output.std_dev)?;
    Ok(())
}
