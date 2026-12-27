//! Colour table of `spec/color_codes.tsv` against the code. This test reads a repository file, so it is not in the package.
#![cfg(test)]
#![expect(clippy::float_cmp, reason = "exact values are compared on purpose")]
use ricemath_circuits::*;

const TSV: &str = include_str!("../spec/color_codes.tsv");

fn f(s: &str) -> f64 {
    s.parse().unwrap()
}

fn color(name: &str) -> Color {
    match name {
        "black" => Color::Black,
        "brown" => Color::Brown,
        "red" => Color::Red,
        "orange" => Color::Orange,
        "yellow" => Color::Yellow,
        "green" => Color::Green,
        "blue" => Color::Blue,
        "violet" => Color::Violet,
        "grey" => Color::Grey,
        "white" => Color::White,
        "gold" => Color::Gold,
        "silver" => Color::Silver,
        "none" => Color::None,
        _ => panic!("colour {name}"),
    }
}

#[test]
fn spec_table_agrees_with_the_code() {
    for l in TSV.lines().skip(1) {
        let c: Vec<_> = l.split('\t').collect();
        let col = color(c[0]);
        if let Some(d) = col.digit() {
            assert_eq!(c[1], d.to_string());
        } else {
            assert_eq!(c[1], "");
        }
        if !c[3].is_empty() {
            let mut bands = vec![Color::Brown, Color::Black, Color::Black, col];
            if col == Color::None {
                bands.truncate(3);
            }
            assert_eq!(
                resistor_from_colors(&bands).unwrap().tolerance_percent,
                f(c[3])
            );
        }
        if !c[4].is_empty() {
            let bands = [
                Color::Brown,
                Color::Black,
                Color::Black,
                Color::Black,
                Color::Brown,
                col,
            ];
            assert_eq!(
                resistor_from_colors(&bands).unwrap().temp_coeff_ppm,
                Some(f(c[4]))
            );
        }
    }
}
