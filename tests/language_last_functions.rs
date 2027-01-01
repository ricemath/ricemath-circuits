//! Coverage of the last plain record functions in Ada, Excel and Go.
use std::{fs, path::Path};

#[test]
fn last_functions_have_callable_names_or_technical_reasons() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("ada").is_dir() {
        eprintln!("SKIP: language folders are absent from the crate package");
        return;
    }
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

#[test]
fn named_gaps_are_removed() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("tools/language_gaps").is_dir() {
        eprintln!("SKIP: language gap lists are absent from the crate package");
        return;
    }
    for language in ["ada", "excel", "go"] {
        let path = root.join(format!("tools/language_gaps/{language}.txt"));
        let text = if path.exists() {
            fs::read_to_string(path).unwrap()
        } else {
            String::new()
        };
        let mut names = vec![
            "divider_from_e_series",
            "led_resistor_from_e_series",
            "wire_voltage_drop",
        ];
        if language == "ada" {
            names.extend(["identity", "wire_voltage_drop_u"]);
        }
        if language == "excel" {
            names.extend(["parallel_exact", "wire_voltage_drop_u"]);
        }
        for name in names {
            assert!(
                !text.lines().any(|line| line == name),
                "{language}: {name} remains a gap"
            );
        }
    }
}
