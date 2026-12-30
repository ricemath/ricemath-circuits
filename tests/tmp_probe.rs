//! probe
use ricemath_circuits::*;
#[test]
fn probe() {
    for (v, s) in [(1.0e-3, Series::E6), (1.0e9, Series::E96), (123.0, Series::E96)] {
        eprintln!("below {v}"); let _ = e_series_below(v, s);
        eprintln!("is {v}"); let _ = is_e_series(v, s);
    }
    eprintln!("colour");
    let mut bands = [Color::Black; 4];
    eprintln!("{:?}", resistor_color_code(5.0e6, 5.0, 4, &mut bands));
    eprintln!("{:?}", resistor_color_code(10.0, 5.0, 4, &mut bands));
    eprintln!("{:?}", resistor_from_colors(&bands));
}
