# Provenance

No external mathematics source was read for the identity function.
Before using a source, record its licence, use and citation here.
Every citation needs a source, locator and read value (`direct`, `via` or `none`).
Write `missing` for a locator that was not read.

## E series of standard values

- Free sources only (owner decision of 2026-12-25), all with locator missing and read none in this work; the owner read them on 2026-12-25. Used for the names of the series, the digits and the usual tolerance of each (`spec/e_series.tsv`); the generator is `tools/oracle/e_series.py`.
  - E192 and E96 digits: MIL-R-10509J (2007), Table III, page 3, https://everyspec.com/MIL-SPECS/MIL-SPECS-MIL-R/MIL-R-10509J_10417/ . Two entries of the table are misprints (93.5 for 83.5, 36.8 for 38.8). It confirms 920, not 919.
  - E96, E24, E12: MIL-PRF-39017G, Table VI, https://resistors.emilspec.com/MIL-PRF-39017/page5.html . E48, E6 and E3 are each second value of E96, E12 and E6.
  - Tolerance of E6 to E96: University of Notre Dame, EIA Standard Resistor Values, https://academicweb.nd.edu/~jott/Measurements/Sensors/Standard_Resistor_Values.pdf ; of E192: MIL-R-10509J, Table III.
  - No free source gives the tolerance of E3: `series_tolerance_percent(E3)` gives `Error::NoValue`.
- Uniform (rectangular) distribution, standard deviation a/sqrt(3): JCGM 100:2008 (GUM), locator clause 4.3.7 eq. (7), read direct.

## Colour codes, number marks and wire gauges

- Colours, digits, multipliers and tolerances (`spec/color_codes.tsv`); all free sources, locator missing, read none in this work:
  - digits, multipliers, tolerances 1, 2, 5, 10, 20: MIL-STD-1285D change 3 (2019), Table II, https://everyspec.com/MIL-STD/MIL-STD-1100-1299/MIL-STD-1285D_CHG-3_56041/ ; MIL-PRF-22684F, Table B-II, https://resistors.emilspec.com/MIL-PRF-22684/page19.html
  - tolerances 0.5, 0.25, 0.1 and the four temperature colours (brown 100, red 50, orange 15, yellow 25 ppm/K): Colorado State University ECE103, Standard Resistor color code, https://www.engr.colostate.edu/ECE103/FA13/general%20info/Standard%20Resistor%20color%20code.htm ; Ohio State University, resistor colour code sheet, https://www.asc.ohio-state.edu/kagan.1/holography/H455/pdfs/ResistorColorCode.pdf
  - No free source gives the sixth band black, green, blue, violet or grey: `resistor_from_colors` gives `Error::NoValue`.
- Marks on resistors: MIL-PRF-39017G 1.2.1.5.1, MIL-PRF-22684F 6.2.2.3; letters K and M: MIL-PRF-49462C, https://resistors.emilspec.com/MIL-PRF-49462/page2.html
- Marks on capacitors: MIL-PRF-20M 1.2.1.3, https://capacitors.emilspec.com/MIL-PRF-20/page2.html ; letter as decimal point: IIT Kharagpur Virtual Labs, https://be-iitkgp.vlabs.ac.in/exp/familiarisation-capacitor/theory.html ; prefixes: https://physics.nist.gov/cuu/Units/prefixes.html
- Number marks (4R7, 472, 4702, 4K7): sources as listed above.
- AWG diameter 0.127 mm * 92^((36 - n) / 39): National Bureau of Standards, Copper Wire Tables, Handbook 100 (1966), locator section 2.2, read direct.
- Resistance of a wire R = rho * L / A: Ling, Moebs, Sanny, University Physics Volume 2 (OpenStax 2016), locator eq. (9.9) section 9.3, read direct.
- 555 timer times: Texas Instruments xx555 data sheet SLFS022K, locator sections 6.3.1 and 6.3.2, read direct.
- Decibel: Recommendation ITU-R V.574-5 (2015), locator section 1.2, read direct.

<!-- parts -->
