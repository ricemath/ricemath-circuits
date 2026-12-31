//! Coverage of the last plain record functions in Ada, Excel and Go.
use std::{fs, path::Path};

#[test]
fn last_functions_have_callable_names_or_technical_reasons() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let ada = fs::read_to_string(root.join("ada/src/ricemath_circuits.ads")).unwrap();
    for name in [
        "Divider_From_E_Series",
        "Identity",
        "Led_Resistor_From_E_Series",
        "Wire_Voltage_Drop",
        "Wire_Voltage_Drop_U",
    ] {
        assert!(
            ada.contains(&format!("function {name}\n"))
                || ada.contains(&format!("function {name} (")),
            "Ada lacks {name}"
        );
    }
    let excel = fs::read_to_string(root.join("excel/src/generated.ts")).unwrap();
    for name in [
        "DIVIDER_FROM_E_SERIES",
        "LED_RESISTOR_FROM_E_SERIES",
        "WIRE_VOLTAGE_DROP",
    ] {
        assert!(excel.contains(name), "Excel lacks {name}");
    }
    let reasons = fs::read_to_string(root.join("docs/language-coverage.md")).unwrap();
    for name in ["parallel_exact", "wire_voltage_drop_u"] {
        assert!(
            reasons.contains(&format!("| excel | {name} |")),
            "Excel lacks reason for {name}"
        );
    }
}
