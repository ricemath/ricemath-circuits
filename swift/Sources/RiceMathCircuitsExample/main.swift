import RiceMathCircuits

print(try rcCutoffHz(r: 10000.0, c: 1e-8))
let colors = try resistorColorCode(value: 4700.0, tolerancePercent: 5.0, bands: 4)
print(colors.map { "\($0)" }.joined(separator: " "))
let spread = try bandwidthHzUncertain(
    centerHz: Measured(value: 1000.0, stdDev: 10.0), q: Measured(value: 5.0, stdDev: 0.1))
print(spread.value, spread.stdDev, spread.warning)
do {
    _ = try rcCutoffHz(r: -1.0, c: 1e-8)
} catch let error as CircuitsError {
    print(error.kind, error.argument, error.reason)
}
