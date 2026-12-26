//! The example of docs/guide/numbers-with-an-uncertainty.md: two 5 percent resistors in parallel.
#![expect(
    clippy::print_stdout,
    reason = "the program writes its report to the output"
)]
#![expect(clippy::unwrap_used, reason = "a failure stops the program on purpose")]
use ricemath_circuits::{parallel, parallel_u, tolerance};

fn main() {
    let r1 = tolerance(1000.0, 5.0).unwrap();
    let r2 = tolerance(2200.0, 5.0).unwrap();
    let plain = parallel(&[1000.0, 2200.0]).unwrap();
    let uncertain = parallel_u(&[r1, r2]).unwrap();
    println!("{plain:.3}");
    println!("{:.3} +/- {:.3}", uncertain.value, uncertain.std_dev);
}
