//! The example of README.md: the resistor of an LED.
#![expect(
    clippy::print_stdout,
    reason = "the program writes its report to the output"
)]
#![expect(clippy::unwrap_used, reason = "a failure stops the program on purpose")]
use ricemath_circuits::led_resistor;

fn main() {
    // 5 V supply, a 2 V LED, 20 mA.
    let ohm = led_resistor(5.0, 2.0, 0.02).unwrap();
    println!("{ohm}");
}
