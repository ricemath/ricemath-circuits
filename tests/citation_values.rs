//! Numeric checks of the rules in docs/methods/series.md (definition of the series search functions).
use ricemath_circuits::{Series, e_series_above, e_series_below, is_e_series, nearest_e_series};

// Hand-written case from the definition: E12 digits include 470 and 560 (values d x 10^k).
#[test]
fn series_search_follows_the_definition() {
    // below/above of 4800 in E12 are 4700 and 5600.
    assert_eq!(e_series_below(4800.0, Series::E12), Ok(4700.0));
    assert_eq!(e_series_above(4800.0, Series::E12), Ok(5600.0));
    // A member: below(v) = v and above(v) = v.
    assert!(is_e_series(4700.0, Series::E12));
    assert!(!is_e_series(4800.0, Series::E12));
    // Above the last digit of a decade, the next decade starts with the first digit.
    assert_eq!(e_series_above(9000.0, Series::E12), Ok(10_000.0));
    // Limit sqrt(a b) of the nearest value by ratio: sqrt(4700 * 5600) = 5130.3.
    let limit = (4700.0_f64 * 5600.0).sqrt();
    assert_eq!(nearest_e_series(limit * 0.999, Series::E12), Ok(4700.0));
    assert_eq!(nearest_e_series(limit * 1.001, Series::E12), Ok(5600.0));
}
