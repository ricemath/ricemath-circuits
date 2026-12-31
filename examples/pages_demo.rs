//! The example of README.md: the resistor of an LED.
use ricemath_circuits::led_resistor;

fn main() -> Result<(), Box<dyn core::error::Error>> {
    use std::io::Write;
    let mut stdout = std::io::stdout().lock();
    // 5 V supply, a 2 V LED, 20 mA.
    let ohm = led_resistor(5.0, 2.0, 0.02)?;
    writeln!(stdout, "{ohm}")?;
    Ok(())
}
