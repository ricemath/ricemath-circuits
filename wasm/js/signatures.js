// @generated signatures.js: the call table of @ricemath/circuits. Written by tools/gen_wasm.py. Do not edit by hand.
export const signatures = {
 "adcCode": {
  "sym": "rm_circuits_adc_code",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "vRef",
    "t": "f64"
   },
   {
    "n": "bits",
    "t": "u32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "u32"
   }
  ]
 },
 "adcVoltage": {
  "sym": "rm_circuits_adc_voltage",
  "args": [
   {
    "n": "code",
    "t": "u32"
   },
   {
    "n": "vRef",
    "t": "f64"
   },
   {
    "n": "bits",
    "t": "u32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "adcVoltagePropagate": {
  "sym": "rm_circuits_adc_voltage_propagate",
  "args": [
   {
    "n": "code",
    "t": "u32"
   },
   {
    "n": "bits",
    "t": "u32"
   },
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "adcVoltageU": {
  "sym": "rm_circuits_adc_voltage_u",
  "args": [
   {
    "n": "code",
    "t": "u32"
   },
   {
    "n": "vRef",
    "t": "measured"
   },
   {
    "n": "bits",
    "t": "u32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "amplitudeRatioFromDb": {
  "sym": "rm_circuits_amplitude_ratio_from_db",
  "args": [
   {
    "n": "db",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "amplitudeRatioFromDbPropagate": {
  "sym": "rm_circuits_amplitude_ratio_from_db_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "amplitudeRatioFromDbU": {
  "sym": "rm_circuits_amplitude_ratio_from_db_u",
  "args": [
   {
    "n": "db",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "awgAreaMm2": {
  "sym": "rm_circuits_awg_area_mm2",
  "args": [
   {
    "n": "gauge",
    "t": "i32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "awgDiameterMm": {
  "sym": "rm_circuits_awg_diameter_mm",
  "args": [
   {
    "n": "gauge",
    "t": "i32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "awgFromDiameterMm": {
  "sym": "rm_circuits_awg_from_diameter_mm",
  "args": [
   {
    "n": "diameterMm",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "awgFromDiameterMmPropagate": {
  "sym": "rm_circuits_awg_from_diameter_mm_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "awgFromDiameterMmU": {
  "sym": "rm_circuits_awg_from_diameter_mm_u",
  "args": [
   {
    "n": "diameterMm",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "bandwidthHz": {
  "sym": "rm_circuits_bandwidth_hz",
  "args": [
   {
    "n": "centerHz",
    "t": "f64"
   },
   {
    "n": "q",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "bandwidthHzPropagate": {
  "sym": "rm_circuits_bandwidth_hz_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "bandwidthHzU": {
  "sym": "rm_circuits_bandwidth_hz_u",
  "args": [
   {
    "n": "centerHz",
    "t": "measured"
   },
   {
    "n": "q",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "batteryLifeH": {
  "sym": "rm_circuits_battery_life_h",
  "args": [
   {
    "n": "capacityAh",
    "t": "f64"
   },
   {
    "n": "currentA",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "batteryLifeHPropagate": {
  "sym": "rm_circuits_battery_life_h_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "batteryLifeHU": {
  "sym": "rm_circuits_battery_life_h_u",
  "args": [
   {
    "n": "capacityAh",
    "t": "measured"
   },
   {
    "n": "currentA",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "capacitorEnergyJ": {
  "sym": "rm_circuits_capacitor_energy_j",
  "args": [
   {
    "n": "capacitanceF",
    "t": "f64"
   },
   {
    "n": "voltage",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "capacitorEnergyJPropagate": {
  "sym": "rm_circuits_capacitor_energy_j_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "capacitorEnergyJU": {
  "sym": "rm_circuits_capacitor_energy_j_u",
  "args": [
   {
    "n": "capacitanceF",
    "t": "measured"
   },
   {
    "n": "voltage",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "capacitorFromMark": {
  "sym": "rm_circuits_capacitor_from_mark",
  "args": [
   {
    "n": "text",
    "t": "text"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "capacitorsParallel": {
  "sym": "rm_circuits_capacitors_parallel",
  "args": [
   {
    "n": "values",
    "t": "f64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "capacitorsParallelU": {
  "sym": "rm_circuits_capacitors_parallel_u",
  "args": [
   {
    "n": "values",
    "t": "measureds"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "capacitorsSeries": {
  "sym": "rm_circuits_capacitors_series",
  "args": [
   {
    "n": "values",
    "t": "f64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "capacitorsSeriesU": {
  "sym": "rm_circuits_capacitors_series_u",
  "args": [
   {
    "n": "values",
    "t": "measureds"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "currentDivider": {
  "sym": "rm_circuits_current_divider",
  "args": [
   {
    "n": "iIn",
    "t": "f64"
   },
   {
    "n": "rBranch",
    "t": "f64"
   },
   {
    "n": "rOther",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "currentDividerPropagate": {
  "sym": "rm_circuits_current_divider_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "currentDividerU": {
  "sym": "rm_circuits_current_divider_u",
  "args": [
   {
    "n": "iIn",
    "t": "measured"
   },
   {
    "n": "rBranch",
    "t": "measured"
   },
   {
    "n": "rOther",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "dbFromAmplitudeRatio": {
  "sym": "rm_circuits_db_from_amplitude_ratio",
  "args": [
   {
    "n": "ratio",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "dbFromAmplitudeRatioPropagate": {
  "sym": "rm_circuits_db_from_amplitude_ratio_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "dbFromAmplitudeRatioU": {
  "sym": "rm_circuits_db_from_amplitude_ratio_u",
  "args": [
   {
    "n": "ratio",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "dbFromPowerRatio": {
  "sym": "rm_circuits_db_from_power_ratio",
  "args": [
   {
    "n": "ratio",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "dbFromPowerRatioBatch": {
  "sym": "rm_circuits_db_from_power_ratio_batch",
  "args": [
   {
    "n": "ratio",
    "t": "f64s"
   },
   {
    "n": "out",
    "t": "batchOut"
   }
  ],
  "outs": [],
  "batch": true
 },
 "dbFromPowerRatioPropagate": {
  "sym": "rm_circuits_db_from_power_ratio_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "dbFromPowerRatioU": {
  "sym": "rm_circuits_db_from_power_ratio_u",
  "args": [
   {
    "n": "ratio",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "dbmFromWatt": {
  "sym": "rm_circuits_dbm_from_watt",
  "args": [
   {
    "n": "watt",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "dbmFromWattPropagate": {
  "sym": "rm_circuits_dbm_from_watt_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "dbmFromWattU": {
  "sym": "rm_circuits_dbm_from_watt_u",
  "args": [
   {
    "n": "watt",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "deltaToWye": {
  "sym": "rm_circuits_delta_to_wye",
  "args": [
   {
    "n": "rAb",
    "t": "f64"
   },
   {
    "n": "rBc",
    "t": "f64"
   },
   {
    "n": "rCa",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "deltaToWyePropagate": {
  "sym": "rm_circuits_delta_to_wye_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertains",
    "count": 3
   },
   {
    "n": "jacobian",
    "t": "f64sOut",
    "count": 9
   }
  ]
 },
 "deltaToWyeU": {
  "sym": "rm_circuits_delta_to_wye_u",
  "args": [
   {
    "n": "rAb",
    "t": "measured"
   },
   {
    "n": "rBc",
    "t": "measured"
   },
   {
    "n": "rCa",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertains",
    "count": 3
   }
  ]
 },
 "dividerBestPair": {
  "sym": "rm_circuits_divider_best_pair",
  "args": [
   {
    "n": "ratio",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "totalMin",
    "t": "f64"
   },
   {
    "n": "totalMax",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "top",
    "t": "f64"
   },
   {
    "n": "bottom",
    "t": "f64"
   }
  ]
 },
 "dividerFromESeries": {
  "sym": "rm_circuits_divider_from_e_series",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "vOut",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "totalMin",
    "t": "f64"
   },
   {
    "n": "totalMax",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "dividerchoice"
   }
  ]
 },
 "eSeriesAbove": {
  "sym": "rm_circuits_e_series_above",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "eSeriesAbovePropagate": {
  "sym": "rm_circuits_e_series_above_propagate",
  "args": [
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "eSeriesAboveU": {
  "sym": "rm_circuits_e_series_above_u",
  "args": [
   {
    "n": "value",
    "t": "measured"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "eSeriesBelow": {
  "sym": "rm_circuits_e_series_below",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "eSeriesBelowPropagate": {
  "sym": "rm_circuits_e_series_below_propagate",
  "args": [
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "eSeriesBelowU": {
  "sym": "rm_circuits_e_series_below_u",
  "args": [
   {
    "n": "value",
    "t": "measured"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "eSeriesValues": {
  "sym": "rm_circuits_e_series_values",
  "args": [
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "values",
    "t": "u16s"
   }
  ]
 },
 "identity": {
  "sym": "rm_circuits_identity",
  "args": [
   {
    "n": "value",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "impedanceRlcParallel": {
  "sym": "rm_circuits_impedance_rlc_parallel",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "impedance"
   }
  ]
 },
 "impedanceRlcParallelPropagate": {
  "sym": "rm_circuits_impedance_rlc_parallel_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 4
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertains",
    "count": 4
   },
   {
    "n": "jacobian",
    "t": "f64sOut",
    "count": 16
   }
  ]
 },
 "impedanceRlcParallelU": {
  "sym": "rm_circuits_impedance_rlc_parallel_u",
  "args": [
   {
    "n": "frequencyHz",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "inductanceH",
    "t": "measured"
   },
   {
    "n": "capacitanceF",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertains",
    "count": 4
   }
  ]
 },
 "impedanceRlcSeries": {
  "sym": "rm_circuits_impedance_rlc_series",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "impedance"
   }
  ]
 },
 "impedanceRlcSeriesPropagate": {
  "sym": "rm_circuits_impedance_rlc_series_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 4
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertains",
    "count": 4
   },
   {
    "n": "jacobian",
    "t": "f64sOut",
    "count": 16
   }
  ]
 },
 "impedanceRlcSeriesU": {
  "sym": "rm_circuits_impedance_rlc_series_u",
  "args": [
   {
    "n": "frequencyHz",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "inductanceH",
    "t": "measured"
   },
   {
    "n": "capacitanceF",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertains",
    "count": 4
   }
  ]
 },
 "inductorEnergyJ": {
  "sym": "rm_circuits_inductor_energy_j",
  "args": [
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "current",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "inductorEnergyJPropagate": {
  "sym": "rm_circuits_inductor_energy_j_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "inductorEnergyJU": {
  "sym": "rm_circuits_inductor_energy_j_u",
  "args": [
   {
    "n": "inductanceH",
    "t": "measured"
   },
   {
    "n": "current",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "isESeries": {
  "sym": "rm_circuits_is_e_series",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "bool"
   }
  ]
 },
 "lcResonanceHz": {
  "sym": "rm_circuits_lc_resonance_hz",
  "args": [
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "lcResonanceHzBatch": {
  "sym": "rm_circuits_lc_resonance_hz_batch",
  "args": [
   {
    "n": "inductanceH",
    "t": "f64s"
   },
   {
    "n": "capacitanceF",
    "t": "f64s"
   },
   {
    "n": "out",
    "t": "batchOut"
   }
  ],
  "outs": [],
  "batch": true
 },
 "lcResonanceHzPropagate": {
  "sym": "rm_circuits_lc_resonance_hz_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "lcResonanceHzU": {
  "sym": "rm_circuits_lc_resonance_hz_u",
  "args": [
   {
    "n": "inductanceH",
    "t": "measured"
   },
   {
    "n": "capacitanceF",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "ledResistor": {
  "sym": "rm_circuits_led_resistor",
  "args": [
   {
    "n": "vSupply",
    "t": "f64"
   },
   {
    "n": "vForward",
    "t": "f64"
   },
   {
    "n": "currentA",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "ledResistorBatch": {
  "sym": "rm_circuits_led_resistor_batch",
  "args": [
   {
    "n": "vSupply",
    "t": "f64s"
   },
   {
    "n": "vForward",
    "t": "f64s"
   },
   {
    "n": "currentA",
    "t": "f64s"
   },
   {
    "n": "out",
    "t": "batchOut"
   }
  ],
  "outs": [],
  "batch": true
 },
 "ledResistorFromESeries": {
  "sym": "rm_circuits_led_resistor_from_e_series",
  "args": [
   {
    "n": "vSupply",
    "t": "f64"
   },
   {
    "n": "vForward",
    "t": "f64"
   },
   {
    "n": "currentA",
    "t": "f64"
   },
   {
    "n": "ledsInSeries",
    "t": "u32"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ledchoice"
   }
  ]
 },
 "ledResistorPowerW": {
  "sym": "rm_circuits_led_resistor_power_w",
  "args": [
   {
    "n": "vSupply",
    "t": "f64"
   },
   {
    "n": "vForward",
    "t": "f64"
   },
   {
    "n": "currentA",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "ledResistorPowerWPropagate": {
  "sym": "rm_circuits_led_resistor_power_w_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "ledResistorPowerWU": {
  "sym": "rm_circuits_led_resistor_power_w_u",
  "args": [
   {
    "n": "vSupply",
    "t": "measured"
   },
   {
    "n": "vForward",
    "t": "measured"
   },
   {
    "n": "currentA",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "ledResistorPropagate": {
  "sym": "rm_circuits_led_resistor_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "ledResistorU": {
  "sym": "rm_circuits_led_resistor_u",
  "args": [
   {
    "n": "vSupply",
    "t": "measured"
   },
   {
    "n": "vForward",
    "t": "measured"
   },
   {
    "n": "currentA",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "nearestESeries": {
  "sym": "rm_circuits_nearest_e_series",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "nearestESeriesPropagate": {
  "sym": "rm_circuits_nearest_e_series_propagate",
  "args": [
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "nearestESeriesU": {
  "sym": "rm_circuits_nearest_e_series_u",
  "args": [
   {
    "n": "value",
    "t": "measured"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "ohmsLawCurrent": {
  "sym": "rm_circuits_ohms_law_current",
  "args": [
   {
    "n": "voltage",
    "t": "f64"
   },
   {
    "n": "resistance",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "ohmsLawCurrentPropagate": {
  "sym": "rm_circuits_ohms_law_current_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "ohmsLawCurrentU": {
  "sym": "rm_circuits_ohms_law_current_u",
  "args": [
   {
    "n": "voltage",
    "t": "measured"
   },
   {
    "n": "resistance",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "ohmsLawResistance": {
  "sym": "rm_circuits_ohms_law_resistance",
  "args": [
   {
    "n": "voltage",
    "t": "f64"
   },
   {
    "n": "current",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "ohmsLawResistancePropagate": {
  "sym": "rm_circuits_ohms_law_resistance_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "ohmsLawResistanceU": {
  "sym": "rm_circuits_ohms_law_resistance_u",
  "args": [
   {
    "n": "voltage",
    "t": "measured"
   },
   {
    "n": "current",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "ohmsLawVoltage": {
  "sym": "rm_circuits_ohms_law_voltage",
  "args": [
   {
    "n": "current",
    "t": "f64"
   },
   {
    "n": "resistance",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "ohmsLawVoltageBatch": {
  "sym": "rm_circuits_ohms_law_voltage_batch",
  "args": [
   {
    "n": "current",
    "t": "f64s"
   },
   {
    "n": "resistance",
    "t": "f64s"
   },
   {
    "n": "out",
    "t": "batchOut"
   }
  ],
  "outs": [],
  "batch": true
 },
 "ohmsLawVoltagePropagate": {
  "sym": "rm_circuits_ohms_law_voltage_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "ohmsLawVoltageU": {
  "sym": "rm_circuits_ohms_law_voltage_u",
  "args": [
   {
    "n": "current",
    "t": "measured"
   },
   {
    "n": "resistance",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "opampBandwidthHz": {
  "sym": "rm_circuits_opamp_bandwidth_hz",
  "args": [
   {
    "n": "gainBandwidthHz",
    "t": "f64"
   },
   {
    "n": "noiseGain",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "opampBandwidthHzPropagate": {
  "sym": "rm_circuits_opamp_bandwidth_hz_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "opampBandwidthHzU": {
  "sym": "rm_circuits_opamp_bandwidth_hz_u",
  "args": [
   {
    "n": "gainBandwidthHz",
    "t": "measured"
   },
   {
    "n": "noiseGain",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "opampGainInverting": {
  "sym": "rm_circuits_opamp_gain_inverting",
  "args": [
   {
    "n": "rF",
    "t": "f64"
   },
   {
    "n": "rIn",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "opampGainInvertingPropagate": {
  "sym": "rm_circuits_opamp_gain_inverting_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "opampGainInvertingU": {
  "sym": "rm_circuits_opamp_gain_inverting_u",
  "args": [
   {
    "n": "rF",
    "t": "measured"
   },
   {
    "n": "rIn",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "opampGainNoninverting": {
  "sym": "rm_circuits_opamp_gain_noninverting",
  "args": [
   {
    "n": "rF",
    "t": "f64"
   },
   {
    "n": "rG",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "opampGainNoninvertingPropagate": {
  "sym": "rm_circuits_opamp_gain_noninverting_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "opampGainNoninvertingU": {
  "sym": "rm_circuits_opamp_gain_noninverting_u",
  "args": [
   {
    "n": "rF",
    "t": "measured"
   },
   {
    "n": "rG",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "opampOutputDifference": {
  "sym": "rm_circuits_opamp_output_difference",
  "args": [
   {
    "n": "gain",
    "t": "f64"
   },
   {
    "n": "vPlus",
    "t": "f64"
   },
   {
    "n": "vMinus",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "opampOutputDifferencePropagate": {
  "sym": "rm_circuits_opamp_output_difference_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "opampOutputDifferenceU": {
  "sym": "rm_circuits_opamp_output_difference_u",
  "args": [
   {
    "n": "gain",
    "t": "measured"
   },
   {
    "n": "vPlus",
    "t": "measured"
   },
   {
    "n": "vMinus",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "parallel": {
  "sym": "rm_circuits_parallel",
  "args": [
   {
    "n": "values",
    "t": "f64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "parallelExact": {
  "sym": "rm_circuits_parallel_exact",
  "args": [
   {
    "n": "values",
    "t": "u64s"
   }
  ],
  "outs": [
   {
    "n": "numerator",
    "t": "u64"
   },
   {
    "n": "denominator",
    "t": "u64"
   }
  ]
 },
 "parallelU": {
  "sym": "rm_circuits_parallel_u",
  "args": [
   {
    "n": "values",
    "t": "measureds"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "powerFromCurrent": {
  "sym": "rm_circuits_power_from_current",
  "args": [
   {
    "n": "current",
    "t": "f64"
   },
   {
    "n": "resistance",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "powerFromCurrentPropagate": {
  "sym": "rm_circuits_power_from_current_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "powerFromCurrentU": {
  "sym": "rm_circuits_power_from_current_u",
  "args": [
   {
    "n": "current",
    "t": "measured"
   },
   {
    "n": "resistance",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "powerFromVoltage": {
  "sym": "rm_circuits_power_from_voltage",
  "args": [
   {
    "n": "voltage",
    "t": "f64"
   },
   {
    "n": "resistance",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "powerFromVoltagePropagate": {
  "sym": "rm_circuits_power_from_voltage_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "powerFromVoltageU": {
  "sym": "rm_circuits_power_from_voltage_u",
  "args": [
   {
    "n": "voltage",
    "t": "measured"
   },
   {
    "n": "resistance",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "powerRatioFromDb": {
  "sym": "rm_circuits_power_ratio_from_db",
  "args": [
   {
    "n": "db",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "powerRatioFromDbPropagate": {
  "sym": "rm_circuits_power_ratio_from_db_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "powerRatioFromDbU": {
  "sym": "rm_circuits_power_ratio_from_db_u",
  "args": [
   {
    "n": "db",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "qualityFactorParallel": {
  "sym": "rm_circuits_quality_factor_parallel",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "qualityFactorParallelPropagate": {
  "sym": "rm_circuits_quality_factor_parallel_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "qualityFactorParallelU": {
  "sym": "rm_circuits_quality_factor_parallel_u",
  "args": [
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "inductanceH",
    "t": "measured"
   },
   {
    "n": "capacitanceF",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "qualityFactorSeries": {
  "sym": "rm_circuits_quality_factor_series",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "qualityFactorSeriesPropagate": {
  "sym": "rm_circuits_quality_factor_series_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "qualityFactorSeriesU": {
  "sym": "rm_circuits_quality_factor_series_u",
  "args": [
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "inductanceH",
    "t": "measured"
   },
   {
    "n": "capacitanceF",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rcChargeVoltage": {
  "sym": "rm_circuits_rc_charge_voltage",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   },
   {
    "n": "timeS",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rcChargeVoltagePropagate": {
  "sym": "rm_circuits_rc_charge_voltage_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 4
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 4
   }
  ]
 },
 "rcChargeVoltageU": {
  "sym": "rm_circuits_rc_charge_voltage_u",
  "args": [
   {
    "n": "vIn",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   },
   {
    "n": "timeS",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rcCutoffHz": {
  "sym": "rm_circuits_rc_cutoff_hz",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rcCutoffHzBatch": {
  "sym": "rm_circuits_rc_cutoff_hz_batch",
  "args": [
   {
    "n": "r",
    "t": "f64s"
   },
   {
    "n": "c",
    "t": "f64s"
   },
   {
    "n": "out",
    "t": "batchOut"
   }
  ],
  "outs": [],
  "batch": true
 },
 "rcCutoffHzPropagate": {
  "sym": "rm_circuits_rc_cutoff_hz_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "rcCutoffHzU": {
  "sym": "rm_circuits_rc_cutoff_hz_u",
  "args": [
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rcDischargeVoltage": {
  "sym": "rm_circuits_rc_discharge_voltage",
  "args": [
   {
    "n": "vStart",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   },
   {
    "n": "timeS",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rcDischargeVoltagePropagate": {
  "sym": "rm_circuits_rc_discharge_voltage_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 4
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 4
   }
  ]
 },
 "rcDischargeVoltageU": {
  "sym": "rm_circuits_rc_discharge_voltage_u",
  "args": [
   {
    "n": "vStart",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   },
   {
    "n": "timeS",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rcHighpassGain": {
  "sym": "rm_circuits_rc_highpass_gain",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rcHighpassGainPropagate": {
  "sym": "rm_circuits_rc_highpass_gain_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "rcHighpassGainU": {
  "sym": "rm_circuits_rc_highpass_gain_u",
  "args": [
   {
    "n": "frequencyHz",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rcHighpassPhaseRad": {
  "sym": "rm_circuits_rc_highpass_phase_rad",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rcHighpassPhaseRadPropagate": {
  "sym": "rm_circuits_rc_highpass_phase_rad_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "rcHighpassPhaseRadU": {
  "sym": "rm_circuits_rc_highpass_phase_rad_u",
  "args": [
   {
    "n": "frequencyHz",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rcLowpassGain": {
  "sym": "rm_circuits_rc_lowpass_gain",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rcLowpassGainPropagate": {
  "sym": "rm_circuits_rc_lowpass_gain_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "rcLowpassGainU": {
  "sym": "rm_circuits_rc_lowpass_gain_u",
  "args": [
   {
    "n": "frequencyHz",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rcLowpassPhaseRad": {
  "sym": "rm_circuits_rc_lowpass_phase_rad",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rcLowpassPhaseRadPropagate": {
  "sym": "rm_circuits_rc_lowpass_phase_rad_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "rcLowpassPhaseRadU": {
  "sym": "rm_circuits_rc_lowpass_phase_rad_u",
  "args": [
   {
    "n": "frequencyHz",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rcPairForCutoff": {
  "sym": "rm_circuits_rc_pair_for_cutoff",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "cMinF",
    "t": "f64"
   },
   {
    "n": "cMaxF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ]
 },
 "rcTimeConstant": {
  "sym": "rm_circuits_rc_time_constant",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rcTimeConstantPropagate": {
  "sym": "rm_circuits_rc_time_constant_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "rcTimeConstantU": {
  "sym": "rm_circuits_rc_time_constant_u",
  "args": [
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rcTimeToVoltage": {
  "sym": "rm_circuits_rc_time_to_voltage",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   },
   {
    "n": "vTarget",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rcTimeToVoltagePropagate": {
  "sym": "rm_circuits_rc_time_to_voltage_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 4
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 4
   }
  ]
 },
 "rcTimeToVoltageU": {
  "sym": "rm_circuits_rc_time_to_voltage_u",
  "args": [
   {
    "n": "vIn",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   },
   {
    "n": "vTarget",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "reactanceCapacitor": {
  "sym": "rm_circuits_reactance_capacitor",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "reactanceCapacitorPropagate": {
  "sym": "rm_circuits_reactance_capacitor_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "reactanceCapacitorU": {
  "sym": "rm_circuits_reactance_capacitor_u",
  "args": [
   {
    "n": "frequencyHz",
    "t": "measured"
   },
   {
    "n": "capacitanceF",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "reactanceInductor": {
  "sym": "rm_circuits_reactance_inductor",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "reactanceInductorPropagate": {
  "sym": "rm_circuits_reactance_inductor_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "reactanceInductorU": {
  "sym": "rm_circuits_reactance_inductor_u",
  "args": [
   {
    "n": "frequencyHz",
    "t": "measured"
   },
   {
    "n": "inductanceH",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "resistorBestPair": {
  "sym": "rm_circuits_resistor_best_pair",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "pair"
   }
  ]
 },
 "resistorColorCode": {
  "sym": "rm_circuits_resistor_color_code",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "tolerancePercent",
    "t": "f64"
   },
   {
    "n": "bands",
    "t": "usize"
   }
  ],
  "outs": [
   {
    "n": "colors",
    "t": "colors",
    "count": "bands"
   }
  ]
 },
 "resistorColorCodePropagate": {
  "sym": "rm_circuits_resistor_color_code_propagate",
  "args": [
   {
    "n": "tolerancePercent",
    "t": "f64"
   },
   {
    "n": "bands",
    "t": "usize"
   },
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "colors",
    "t": "colors",
    "count": "bands"
   },
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "resistorColorCodeU": {
  "sym": "rm_circuits_resistor_color_code_u",
  "args": [
   {
    "n": "value",
    "t": "measured"
   },
   {
    "n": "tolerancePercent",
    "t": "f64"
   },
   {
    "n": "bands",
    "t": "usize"
   }
  ],
  "outs": [
   {
    "n": "colors",
    "t": "colors",
    "count": "bands"
   },
   {
    "n": "result",
    "t": "uncertain"
   }
  ]
 },
 "resistorFromColors": {
  "sym": "rm_circuits_resistor_from_colors",
  "args": [
   {
    "n": "bands",
    "t": "colors"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "rcolors"
   }
  ]
 },
 "resistorFromMark": {
  "sym": "rm_circuits_resistor_from_mark",
  "args": [
   {
    "n": "text",
    "t": "text"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rlCutoffHz": {
  "sym": "rm_circuits_rl_cutoff_hz",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rlCutoffHzPropagate": {
  "sym": "rm_circuits_rl_cutoff_hz_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "rlCutoffHzU": {
  "sym": "rm_circuits_rl_cutoff_hz_u",
  "args": [
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "inductanceH",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "rlTimeConstant": {
  "sym": "rm_circuits_rl_time_constant",
  "args": [
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "rlTimeConstantPropagate": {
  "sym": "rm_circuits_rl_time_constant_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "rlTimeConstantU": {
  "sym": "rm_circuits_rl_time_constant_u",
  "args": [
   {
    "n": "inductanceH",
    "t": "measured"
   },
   {
    "n": "r",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "series": {
  "sym": "rm_circuits_series",
  "args": [
   {
    "n": "values",
    "t": "f64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "seriesTolerancePercent": {
  "sym": "rm_circuits_series_tolerance_percent",
  "args": [
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "seriesU": {
  "sym": "rm_circuits_series_u",
  "args": [
   {
    "n": "values",
    "t": "measureds"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "timer555Astable": {
  "sym": "rm_circuits_timer_555_astable",
  "args": [
   {
    "n": "ra",
    "t": "f64"
   },
   {
    "n": "rb",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "astable"
   }
  ]
 },
 "timer555AstablePropagate": {
  "sym": "rm_circuits_timer_555_astable_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertains",
    "count": 5
   },
   {
    "n": "jacobian",
    "t": "f64sOut",
    "count": 15
   }
  ]
 },
 "timer555AstableU": {
  "sym": "rm_circuits_timer_555_astable_u",
  "args": [
   {
    "n": "ra",
    "t": "measured"
   },
   {
    "n": "rb",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertains",
    "count": 5
   }
  ]
 },
 "timer555Monostable": {
  "sym": "rm_circuits_timer_555_monostable",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "timer555MonostablePropagate": {
  "sym": "rm_circuits_timer_555_monostable_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 2
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 2
   }
  ]
 },
 "timer555MonostableU": {
  "sym": "rm_circuits_timer_555_monostable_u",
  "args": [
   {
    "n": "r",
    "t": "measured"
   },
   {
    "n": "c",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "timer555Parts": {
  "sym": "rm_circuits_timer_555_parts",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "duty",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "ra",
    "t": "f64"
   },
   {
    "n": "rb",
    "t": "f64"
   }
  ]
 },
 "tolerance": {
  "sym": "rm_circuits_tolerance",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "percent",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "measured"
   }
  ]
 },
 "voltageDivider": {
  "sym": "rm_circuits_voltage_divider",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "rTop",
    "t": "f64"
   },
   {
    "n": "rBottom",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "voltageDividerBatch": {
  "sym": "rm_circuits_voltage_divider_batch",
  "args": [
   {
    "n": "vIn",
    "t": "f64s"
   },
   {
    "n": "rTop",
    "t": "f64s"
   },
   {
    "n": "rBottom",
    "t": "f64s"
   },
   {
    "n": "out",
    "t": "batchOut"
   }
  ],
  "outs": [],
  "batch": true
 },
 "voltageDividerLoaded": {
  "sym": "rm_circuits_voltage_divider_loaded",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "rTop",
    "t": "f64"
   },
   {
    "n": "rBottom",
    "t": "f64"
   },
   {
    "n": "rLoad",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "voltageDividerLoadedPropagate": {
  "sym": "rm_circuits_voltage_divider_loaded_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 4
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 4
   }
  ]
 },
 "voltageDividerLoadedU": {
  "sym": "rm_circuits_voltage_divider_loaded_u",
  "args": [
   {
    "n": "vIn",
    "t": "measured"
   },
   {
    "n": "rTop",
    "t": "measured"
   },
   {
    "n": "rBottom",
    "t": "measured"
   },
   {
    "n": "rLoad",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "voltageDividerPropagate": {
  "sym": "rm_circuits_voltage_divider_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "voltageDividerU": {
  "sym": "rm_circuits_voltage_divider_u",
  "args": [
   {
    "n": "vIn",
    "t": "measured"
   },
   {
    "n": "rTop",
    "t": "measured"
   },
   {
    "n": "rBottom",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "wattFromDbm": {
  "sym": "rm_circuits_watt_from_dbm",
  "args": [
   {
    "n": "dbm",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "wattFromDbmPropagate": {
  "sym": "rm_circuits_watt_from_dbm_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 1
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 1
   }
  ]
 },
 "wattFromDbmU": {
  "sym": "rm_circuits_watt_from_dbm_u",
  "args": [
   {
    "n": "dbm",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "wheatstoneUnknown": {
  "sym": "rm_circuits_wheatstone_unknown",
  "args": [
   {
    "n": "r1",
    "t": "f64"
   },
   {
    "n": "r2",
    "t": "f64"
   },
   {
    "n": "r3",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "wheatstoneUnknownPropagate": {
  "sym": "rm_circuits_wheatstone_unknown_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "wheatstoneUnknownU": {
  "sym": "rm_circuits_wheatstone_unknown_u",
  "args": [
   {
    "n": "r1",
    "t": "measured"
   },
   {
    "n": "r2",
    "t": "measured"
   },
   {
    "n": "r3",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "wheatstoneVoltage": {
  "sym": "rm_circuits_wheatstone_voltage",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "r1",
    "t": "f64"
   },
   {
    "n": "r2",
    "t": "f64"
   },
   {
    "n": "r3",
    "t": "f64"
   },
   {
    "n": "r4",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "wheatstoneVoltagePropagate": {
  "sym": "rm_circuits_wheatstone_voltage_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 5
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 5
   }
  ]
 },
 "wheatstoneVoltageU": {
  "sym": "rm_circuits_wheatstone_voltage_u",
  "args": [
   {
    "n": "vIn",
    "t": "measured"
   },
   {
    "n": "r1",
    "t": "measured"
   },
   {
    "n": "r2",
    "t": "measured"
   },
   {
    "n": "r3",
    "t": "measured"
   },
   {
    "n": "r4",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "wireResistance": {
  "sym": "rm_circuits_wire_resistance",
  "args": [
   {
    "n": "lengthM",
    "t": "f64"
   },
   {
    "n": "areaM2",
    "t": "f64"
   },
   {
    "n": "resistivityOhmM",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ]
 },
 "wireResistancePropagate": {
  "sym": "rm_circuits_wire_resistance_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertain"
   },
   {
    "n": "gradient",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "wireResistanceU": {
  "sym": "rm_circuits_wire_resistance_u",
  "args": [
   {
    "n": "lengthM",
    "t": "measured"
   },
   {
    "n": "areaM2",
    "t": "measured"
   },
   {
    "n": "resistivityOhmM",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "wireVoltageDrop": {
  "sym": "rm_circuits_wire_voltage_drop",
  "args": [
   {
    "n": "currentA",
    "t": "f64"
   },
   {
    "n": "lengthM",
    "t": "f64"
   },
   {
    "n": "areaMm2",
    "t": "f64"
   },
   {
    "n": "resistivityOhmM",
    "t": "f64"
   },
   {
    "n": "vSupply",
    "t": "f64"
   },
   {
    "n": "circuit",
    "t": "i32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "wiredrop"
   }
  ]
 },
 "wireVoltageDropU": {
  "sym": "rm_circuits_wire_voltage_drop_u",
  "args": [
   {
    "n": "currentA",
    "t": "measured"
   },
   {
    "n": "lengthM",
    "t": "measured"
   },
   {
    "n": "areaMm2",
    "t": "measured"
   },
   {
    "n": "resistivityOhmM",
    "t": "measured"
   },
   {
    "n": "vSupply",
    "t": "measured"
   },
   {
    "n": "circuit",
    "t": "i32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertain"
   }
  ]
 },
 "wyeToDelta": {
  "sym": "rm_circuits_wye_to_delta",
  "args": [
   {
    "n": "rA",
    "t": "f64"
   },
   {
    "n": "rB",
    "t": "f64"
   },
   {
    "n": "rC",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64sOut",
    "count": 3
   }
  ]
 },
 "wyeToDeltaPropagate": {
  "sym": "rm_circuits_wye_to_delta_propagate",
  "args": [
   {
    "n": "input",
    "t": "group",
    "count": 3
   }
  ],
  "outs": [
   {
    "n": "result",
    "t": "uncertains",
    "count": 3
   },
   {
    "n": "jacobian",
    "t": "f64sOut",
    "count": 9
   }
  ]
 },
 "wyeToDeltaU": {
  "sym": "rm_circuits_wye_to_delta_u",
  "args": [
   {
    "n": "rA",
    "t": "measured"
   },
   {
    "n": "rB",
    "t": "measured"
   },
   {
    "n": "rC",
    "t": "measured"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "uncertains",
    "count": 3
   }
  ]
 },
 "resistorColorCodeF32": {
  "sym": "rm_circuits_resistor_color_code_f32",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "tolerancePercent",
    "t": "f64"
   },
   {
    "n": "bands",
    "t": "usize"
   }
  ],
  "outs": [
   {
    "n": "colors",
    "t": "colors",
    "count": "bands"
   }
  ],
  "plain": {
   "sym": "rm_circuits_resistor_color_code",
   "args": [
    {
     "n": "value",
     "t": "f64"
    },
    {
     "n": "tolerancePercent",
     "t": "f64"
    },
    {
     "n": "bands",
     "t": "usize"
    }
   ],
   "outs": [
    {
     "n": "colors",
     "t": "colors",
     "count": "bands"
    }
   ]
  },
  "form": "f32",
  "base": "resistorColorCode"
 },
 "resistorColorCodeRatio": {
  "args": [
   {
    "n": "value",
    "t": "ratio"
   },
   {
    "n": "tolerancePercent",
    "t": "ratio"
   },
   {
    "n": "bands",
    "t": "usize"
   }
  ],
  "outs": [
   {
    "n": "colors",
    "t": "colors",
    "count": "bands"
   }
  ],
  "sym": "rm_circuits_resistor_color_code_ratio",
  "form": "ratio",
  "base": "resistorColorCode"
 },
 "resistorColorCodeI64": {
  "args": [
   {
    "n": "value",
    "t": "i64"
   },
   {
    "n": "tolerancePercent",
    "t": "i64"
   },
   {
    "n": "bands",
    "t": "usize"
   }
  ],
  "outs": [
   {
    "n": "colors",
    "t": "colors",
    "count": "bands"
   }
  ],
  "sym": "rm_circuits_resistor_color_code_i64",
  "form": "i64",
  "base": "resistorColorCode"
 },
 "ledResistorF32": {
  "sym": "rm_circuits_led_resistor_f32",
  "args": [
   {
    "n": "vSupply",
    "t": "f64"
   },
   {
    "n": "vForward",
    "t": "f64"
   },
   {
    "n": "currentA",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_led_resistor",
   "args": [
    {
     "n": "vSupply",
     "t": "f64"
    },
    {
     "n": "vForward",
     "t": "f64"
    },
    {
     "n": "currentA",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "ledResistor"
 },
 "ledResistorRatio": {
  "args": [
   {
    "n": "vSupply",
    "t": "ratio"
   },
   {
    "n": "vForward",
    "t": "ratio"
   },
   {
    "n": "currentA",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_led_resistor_ratio",
  "form": "ratio",
  "base": "ledResistor"
 },
 "ledResistorI64": {
  "args": [
   {
    "n": "vSupply",
    "t": "i64"
   },
   {
    "n": "vForward",
    "t": "i64"
   },
   {
    "n": "currentA",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_led_resistor_i64",
  "form": "i64",
  "base": "ledResistor"
 },
 "ledResistorPowerWF32": {
  "sym": "rm_circuits_led_resistor_power_w_f32",
  "args": [
   {
    "n": "vSupply",
    "t": "f64"
   },
   {
    "n": "vForward",
    "t": "f64"
   },
   {
    "n": "currentA",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_led_resistor_power_w",
   "args": [
    {
     "n": "vSupply",
     "t": "f64"
    },
    {
     "n": "vForward",
     "t": "f64"
    },
    {
     "n": "currentA",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "ledResistorPowerW"
 },
 "ledResistorPowerWRatio": {
  "args": [
   {
    "n": "vSupply",
    "t": "ratio"
   },
   {
    "n": "vForward",
    "t": "ratio"
   },
   {
    "n": "currentA",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_led_resistor_power_w_ratio",
  "form": "ratio",
  "base": "ledResistorPowerW"
 },
 "ledResistorPowerWI64": {
  "args": [
   {
    "n": "vSupply",
    "t": "i64"
   },
   {
    "n": "vForward",
    "t": "i64"
   },
   {
    "n": "currentA",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_led_resistor_power_w_i64",
  "form": "i64",
  "base": "ledResistorPowerW"
 },
 "timer555AstableF32": {
  "sym": "rm_circuits_timer_555_astable_f32",
  "args": [
   {
    "n": "ra",
    "t": "f64"
   },
   {
    "n": "rb",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "astable"
   }
  ],
  "plain": {
   "sym": "rm_circuits_timer_555_astable",
   "args": [
    {
     "n": "ra",
     "t": "f64"
    },
    {
     "n": "rb",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "astable"
    }
   ]
  },
  "form": "f32",
  "base": "timer555Astable"
 },
 "timer555AstableRatio": {
  "args": [
   {
    "n": "ra",
    "t": "ratio"
   },
   {
    "n": "rb",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "astable"
   }
  ],
  "sym": "rm_circuits_timer_555_astable_ratio",
  "form": "ratio",
  "base": "timer555Astable"
 },
 "timer555AstableI64": {
  "args": [
   {
    "n": "ra",
    "t": "i64"
   },
   {
    "n": "rb",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "astable"
   }
  ],
  "sym": "rm_circuits_timer_555_astable_i64",
  "form": "i64",
  "base": "timer555Astable"
 },
 "timer555MonostableF32": {
  "sym": "rm_circuits_timer_555_monostable_f32",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_timer_555_monostable",
   "args": [
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "timer555Monostable"
 },
 "timer555MonostableRatio": {
  "args": [
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_timer_555_monostable_ratio",
  "form": "ratio",
  "base": "timer555Monostable"
 },
 "timer555MonostableI64": {
  "args": [
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_timer_555_monostable_i64",
  "form": "i64",
  "base": "timer555Monostable"
 },
 "timer555PartsF32": {
  "sym": "rm_circuits_timer_555_parts_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "duty",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "ra",
    "t": "f64"
   },
   {
    "n": "rb",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_timer_555_parts",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "duty",
     "t": "f64"
    },
    {
     "n": "series",
     "t": "series"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "ra",
     "t": "f64"
    },
    {
     "n": "rb",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "timer555Parts"
 },
 "timer555PartsRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "duty",
    "t": "ratio"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "c",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "ra",
    "t": "f64"
   },
   {
    "n": "rb",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_timer_555_parts_ratio",
  "form": "ratio",
  "base": "timer555Parts"
 },
 "timer555PartsI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "duty",
    "t": "i64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "c",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "ra",
    "t": "f64"
   },
   {
    "n": "rb",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_timer_555_parts_i64",
  "form": "i64",
  "base": "timer555Parts"
 },
 "opampGainInvertingF32": {
  "sym": "rm_circuits_opamp_gain_inverting_f32",
  "args": [
   {
    "n": "rF",
    "t": "f64"
   },
   {
    "n": "rIn",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_opamp_gain_inverting",
   "args": [
    {
     "n": "rF",
     "t": "f64"
    },
    {
     "n": "rIn",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "opampGainInverting"
 },
 "opampGainInvertingRatio": {
  "args": [
   {
    "n": "rF",
    "t": "ratio"
   },
   {
    "n": "rIn",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_opamp_gain_inverting_ratio",
  "form": "ratio",
  "base": "opampGainInverting"
 },
 "opampGainInvertingI64": {
  "args": [
   {
    "n": "rF",
    "t": "i64"
   },
   {
    "n": "rIn",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_opamp_gain_inverting_i64",
  "form": "i64",
  "base": "opampGainInverting"
 },
 "opampGainNoninvertingF32": {
  "sym": "rm_circuits_opamp_gain_noninverting_f32",
  "args": [
   {
    "n": "rF",
    "t": "f64"
   },
   {
    "n": "rG",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_opamp_gain_noninverting",
   "args": [
    {
     "n": "rF",
     "t": "f64"
    },
    {
     "n": "rG",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "opampGainNoninverting"
 },
 "opampGainNoninvertingRatio": {
  "args": [
   {
    "n": "rF",
    "t": "ratio"
   },
   {
    "n": "rG",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_opamp_gain_noninverting_ratio",
  "form": "ratio",
  "base": "opampGainNoninverting"
 },
 "opampGainNoninvertingI64": {
  "args": [
   {
    "n": "rF",
    "t": "i64"
   },
   {
    "n": "rG",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_opamp_gain_noninverting_i64",
  "form": "i64",
  "base": "opampGainNoninverting"
 },
 "opampOutputDifferenceF32": {
  "sym": "rm_circuits_opamp_output_difference_f32",
  "args": [
   {
    "n": "gain",
    "t": "f64"
   },
   {
    "n": "vPlus",
    "t": "f64"
   },
   {
    "n": "vMinus",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_opamp_output_difference",
   "args": [
    {
     "n": "gain",
     "t": "f64"
    },
    {
     "n": "vPlus",
     "t": "f64"
    },
    {
     "n": "vMinus",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "opampOutputDifference"
 },
 "opampOutputDifferenceRatio": {
  "args": [
   {
    "n": "gain",
    "t": "ratio"
   },
   {
    "n": "vPlus",
    "t": "ratio"
   },
   {
    "n": "vMinus",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_opamp_output_difference_ratio",
  "form": "ratio",
  "base": "opampOutputDifference"
 },
 "opampOutputDifferenceI64": {
  "args": [
   {
    "n": "gain",
    "t": "i64"
   },
   {
    "n": "vPlus",
    "t": "i64"
   },
   {
    "n": "vMinus",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_opamp_output_difference_i64",
  "form": "i64",
  "base": "opampOutputDifference"
 },
 "opampBandwidthHzF32": {
  "sym": "rm_circuits_opamp_bandwidth_hz_f32",
  "args": [
   {
    "n": "gainBandwidthHz",
    "t": "f64"
   },
   {
    "n": "noiseGain",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_opamp_bandwidth_hz",
   "args": [
    {
     "n": "gainBandwidthHz",
     "t": "f64"
    },
    {
     "n": "noiseGain",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "opampBandwidthHz"
 },
 "opampBandwidthHzRatio": {
  "args": [
   {
    "n": "gainBandwidthHz",
    "t": "ratio"
   },
   {
    "n": "noiseGain",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_opamp_bandwidth_hz_ratio",
  "form": "ratio",
  "base": "opampBandwidthHz"
 },
 "opampBandwidthHzI64": {
  "args": [
   {
    "n": "gainBandwidthHz",
    "t": "i64"
   },
   {
    "n": "noiseGain",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_opamp_bandwidth_hz_i64",
  "form": "i64",
  "base": "opampBandwidthHz"
 },
 "dbFromPowerRatioF32": {
  "sym": "rm_circuits_db_from_power_ratio_f32",
  "args": [
   {
    "n": "ratio",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_db_from_power_ratio",
   "args": [
    {
     "n": "ratio",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "dbFromPowerRatio"
 },
 "dbFromPowerRatioRatio": {
  "args": [
   {
    "n": "ratio",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_db_from_power_ratio_ratio",
  "form": "ratio",
  "base": "dbFromPowerRatio"
 },
 "dbFromPowerRatioI64": {
  "args": [
   {
    "n": "ratio",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_db_from_power_ratio_i64",
  "form": "i64",
  "base": "dbFromPowerRatio"
 },
 "dbFromAmplitudeRatioF32": {
  "sym": "rm_circuits_db_from_amplitude_ratio_f32",
  "args": [
   {
    "n": "ratio",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_db_from_amplitude_ratio",
   "args": [
    {
     "n": "ratio",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "dbFromAmplitudeRatio"
 },
 "dbFromAmplitudeRatioRatio": {
  "args": [
   {
    "n": "ratio",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_db_from_amplitude_ratio_ratio",
  "form": "ratio",
  "base": "dbFromAmplitudeRatio"
 },
 "dbFromAmplitudeRatioI64": {
  "args": [
   {
    "n": "ratio",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_db_from_amplitude_ratio_i64",
  "form": "i64",
  "base": "dbFromAmplitudeRatio"
 },
 "powerRatioFromDbF32": {
  "sym": "rm_circuits_power_ratio_from_db_f32",
  "args": [
   {
    "n": "db",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_power_ratio_from_db",
   "args": [
    {
     "n": "db",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "powerRatioFromDb"
 },
 "powerRatioFromDbRatio": {
  "args": [
   {
    "n": "db",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_power_ratio_from_db_ratio",
  "form": "ratio",
  "base": "powerRatioFromDb"
 },
 "powerRatioFromDbI64": {
  "args": [
   {
    "n": "db",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_power_ratio_from_db_i64",
  "form": "i64",
  "base": "powerRatioFromDb"
 },
 "amplitudeRatioFromDbF32": {
  "sym": "rm_circuits_amplitude_ratio_from_db_f32",
  "args": [
   {
    "n": "db",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_amplitude_ratio_from_db",
   "args": [
    {
     "n": "db",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "amplitudeRatioFromDb"
 },
 "amplitudeRatioFromDbRatio": {
  "args": [
   {
    "n": "db",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_amplitude_ratio_from_db_ratio",
  "form": "ratio",
  "base": "amplitudeRatioFromDb"
 },
 "amplitudeRatioFromDbI64": {
  "args": [
   {
    "n": "db",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_amplitude_ratio_from_db_i64",
  "form": "i64",
  "base": "amplitudeRatioFromDb"
 },
 "dbmFromWattF32": {
  "sym": "rm_circuits_dbm_from_watt_f32",
  "args": [
   {
    "n": "watt",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_dbm_from_watt",
   "args": [
    {
     "n": "watt",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "dbmFromWatt"
 },
 "dbmFromWattRatio": {
  "args": [
   {
    "n": "watt",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_dbm_from_watt_ratio",
  "form": "ratio",
  "base": "dbmFromWatt"
 },
 "dbmFromWattI64": {
  "args": [
   {
    "n": "watt",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_dbm_from_watt_i64",
  "form": "i64",
  "base": "dbmFromWatt"
 },
 "wattFromDbmF32": {
  "sym": "rm_circuits_watt_from_dbm_f32",
  "args": [
   {
    "n": "dbm",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_watt_from_dbm",
   "args": [
    {
     "n": "dbm",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "wattFromDbm"
 },
 "wattFromDbmRatio": {
  "args": [
   {
    "n": "dbm",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_watt_from_dbm_ratio",
  "form": "ratio",
  "base": "wattFromDbm"
 },
 "wattFromDbmI64": {
  "args": [
   {
    "n": "dbm",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_watt_from_dbm_i64",
  "form": "i64",
  "base": "wattFromDbm"
 },
 "adcCodeF32": {
  "sym": "rm_circuits_adc_code_f32",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "vRef",
    "t": "f64"
   },
   {
    "n": "bits",
    "t": "u32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "u32"
   }
  ],
  "plain": {
   "sym": "rm_circuits_adc_code",
   "args": [
    {
     "n": "vIn",
     "t": "f64"
    },
    {
     "n": "vRef",
     "t": "f64"
    },
    {
     "n": "bits",
     "t": "u32"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "u32"
    }
   ]
  },
  "form": "f32",
  "base": "adcCode"
 },
 "adcCodeRatio": {
  "args": [
   {
    "n": "vIn",
    "t": "ratio"
   },
   {
    "n": "vRef",
    "t": "ratio"
   },
   {
    "n": "bits",
    "t": "u32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "u32"
   }
  ],
  "sym": "rm_circuits_adc_code_ratio",
  "form": "ratio",
  "base": "adcCode"
 },
 "adcCodeI64": {
  "args": [
   {
    "n": "vIn",
    "t": "i64"
   },
   {
    "n": "vRef",
    "t": "i64"
   },
   {
    "n": "bits",
    "t": "u32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "u32"
   }
  ],
  "sym": "rm_circuits_adc_code_i64",
  "form": "i64",
  "base": "adcCode"
 },
 "adcVoltageF32": {
  "sym": "rm_circuits_adc_voltage_f32",
  "args": [
   {
    "n": "code",
    "t": "u32"
   },
   {
    "n": "vRef",
    "t": "f64"
   },
   {
    "n": "bits",
    "t": "u32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_adc_voltage",
   "args": [
    {
     "n": "code",
     "t": "u32"
    },
    {
     "n": "vRef",
     "t": "f64"
    },
    {
     "n": "bits",
     "t": "u32"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "adcVoltage"
 },
 "adcVoltageRatio": {
  "args": [
   {
    "n": "code",
    "t": "u32"
   },
   {
    "n": "vRef",
    "t": "ratio"
   },
   {
    "n": "bits",
    "t": "u32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_adc_voltage_ratio",
  "form": "ratio",
  "base": "adcVoltage"
 },
 "adcVoltageI64": {
  "args": [
   {
    "n": "code",
    "t": "u32"
   },
   {
    "n": "vRef",
    "t": "i64"
   },
   {
    "n": "bits",
    "t": "u32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_adc_voltage_i64",
  "form": "i64",
  "base": "adcVoltage"
 },
 "batteryLifeHF32": {
  "sym": "rm_circuits_battery_life_h_f32",
  "args": [
   {
    "n": "capacityAh",
    "t": "f64"
   },
   {
    "n": "currentA",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_battery_life_h",
   "args": [
    {
     "n": "capacityAh",
     "t": "f64"
    },
    {
     "n": "currentA",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "batteryLifeH"
 },
 "batteryLifeHRatio": {
  "args": [
   {
    "n": "capacityAh",
    "t": "ratio"
   },
   {
    "n": "currentA",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_battery_life_h_ratio",
  "form": "ratio",
  "base": "batteryLifeH"
 },
 "batteryLifeHI64": {
  "args": [
   {
    "n": "capacityAh",
    "t": "i64"
   },
   {
    "n": "currentA",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_battery_life_h_i64",
  "form": "i64",
  "base": "batteryLifeH"
 },
 "identityF32": {
  "sym": "rm_circuits_identity_f32",
  "args": [
   {
    "n": "value",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_identity",
   "args": [
    {
     "n": "value",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "identity"
 },
 "identityRatio": {
  "args": [
   {
    "n": "value",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_identity_ratio",
  "form": "ratio",
  "base": "identity"
 },
 "identityI64": {
  "args": [
   {
    "n": "value",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_identity_i64",
  "form": "i64",
  "base": "identity"
 },
 "resistorFromMarkF32": {
  "sym": "rm_circuits_resistor_from_mark_f32",
  "args": [
   {
    "n": "text",
    "t": "text"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_resistor_from_mark",
   "args": [
    {
     "n": "text",
     "t": "text"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "resistorFromMark"
 },
 "capacitorFromMarkF32": {
  "sym": "rm_circuits_capacitor_from_mark_f32",
  "args": [
   {
    "n": "text",
    "t": "text"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_capacitor_from_mark",
   "args": [
    {
     "n": "text",
     "t": "text"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "capacitorFromMark"
 },
 "ohmsLawVoltageF32": {
  "sym": "rm_circuits_ohms_law_voltage_f32",
  "args": [
   {
    "n": "current",
    "t": "f64"
   },
   {
    "n": "resistance",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_ohms_law_voltage",
   "args": [
    {
     "n": "current",
     "t": "f64"
    },
    {
     "n": "resistance",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "ohmsLawVoltage"
 },
 "ohmsLawVoltageRatio": {
  "args": [
   {
    "n": "current",
    "t": "ratio"
   },
   {
    "n": "resistance",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_ohms_law_voltage_ratio",
  "form": "ratio",
  "base": "ohmsLawVoltage"
 },
 "ohmsLawVoltageI64": {
  "args": [
   {
    "n": "current",
    "t": "i64"
   },
   {
    "n": "resistance",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_ohms_law_voltage_i64",
  "form": "i64",
  "base": "ohmsLawVoltage"
 },
 "ohmsLawCurrentF32": {
  "sym": "rm_circuits_ohms_law_current_f32",
  "args": [
   {
    "n": "voltage",
    "t": "f64"
   },
   {
    "n": "resistance",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_ohms_law_current",
   "args": [
    {
     "n": "voltage",
     "t": "f64"
    },
    {
     "n": "resistance",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "ohmsLawCurrent"
 },
 "ohmsLawCurrentRatio": {
  "args": [
   {
    "n": "voltage",
    "t": "ratio"
   },
   {
    "n": "resistance",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_ohms_law_current_ratio",
  "form": "ratio",
  "base": "ohmsLawCurrent"
 },
 "ohmsLawCurrentI64": {
  "args": [
   {
    "n": "voltage",
    "t": "i64"
   },
   {
    "n": "resistance",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_ohms_law_current_i64",
  "form": "i64",
  "base": "ohmsLawCurrent"
 },
 "ohmsLawResistanceF32": {
  "sym": "rm_circuits_ohms_law_resistance_f32",
  "args": [
   {
    "n": "voltage",
    "t": "f64"
   },
   {
    "n": "current",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_ohms_law_resistance",
   "args": [
    {
     "n": "voltage",
     "t": "f64"
    },
    {
     "n": "current",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "ohmsLawResistance"
 },
 "ohmsLawResistanceRatio": {
  "args": [
   {
    "n": "voltage",
    "t": "ratio"
   },
   {
    "n": "current",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_ohms_law_resistance_ratio",
  "form": "ratio",
  "base": "ohmsLawResistance"
 },
 "ohmsLawResistanceI64": {
  "args": [
   {
    "n": "voltage",
    "t": "i64"
   },
   {
    "n": "current",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_ohms_law_resistance_i64",
  "form": "i64",
  "base": "ohmsLawResistance"
 },
 "powerFromVoltageF32": {
  "sym": "rm_circuits_power_from_voltage_f32",
  "args": [
   {
    "n": "voltage",
    "t": "f64"
   },
   {
    "n": "resistance",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_power_from_voltage",
   "args": [
    {
     "n": "voltage",
     "t": "f64"
    },
    {
     "n": "resistance",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "powerFromVoltage"
 },
 "powerFromVoltageRatio": {
  "args": [
   {
    "n": "voltage",
    "t": "ratio"
   },
   {
    "n": "resistance",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_power_from_voltage_ratio",
  "form": "ratio",
  "base": "powerFromVoltage"
 },
 "powerFromVoltageI64": {
  "args": [
   {
    "n": "voltage",
    "t": "i64"
   },
   {
    "n": "resistance",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_power_from_voltage_i64",
  "form": "i64",
  "base": "powerFromVoltage"
 },
 "powerFromCurrentF32": {
  "sym": "rm_circuits_power_from_current_f32",
  "args": [
   {
    "n": "current",
    "t": "f64"
   },
   {
    "n": "resistance",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_power_from_current",
   "args": [
    {
     "n": "current",
     "t": "f64"
    },
    {
     "n": "resistance",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "powerFromCurrent"
 },
 "powerFromCurrentRatio": {
  "args": [
   {
    "n": "current",
    "t": "ratio"
   },
   {
    "n": "resistance",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_power_from_current_ratio",
  "form": "ratio",
  "base": "powerFromCurrent"
 },
 "powerFromCurrentI64": {
  "args": [
   {
    "n": "current",
    "t": "i64"
   },
   {
    "n": "resistance",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_power_from_current_i64",
  "form": "i64",
  "base": "powerFromCurrent"
 },
 "seriesF32": {
  "sym": "rm_circuits_series_f32",
  "args": [
   {
    "n": "values",
    "t": "f64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_series",
   "args": [
    {
     "n": "values",
     "t": "f64s"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "series"
 },
 "seriesRatio": {
  "args": [
   {
    "n": "values",
    "t": "ratios"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_series_ratio",
  "form": "ratio",
  "base": "series"
 },
 "seriesI64": {
  "args": [
   {
    "n": "values",
    "t": "i64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_series_i64",
  "form": "i64",
  "base": "series"
 },
 "parallelF32": {
  "sym": "rm_circuits_parallel_f32",
  "args": [
   {
    "n": "values",
    "t": "f64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_parallel",
   "args": [
    {
     "n": "values",
     "t": "f64s"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "parallel"
 },
 "parallelRatio": {
  "args": [
   {
    "n": "values",
    "t": "ratios"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_parallel_ratio",
  "form": "ratio",
  "base": "parallel"
 },
 "parallelI64": {
  "args": [
   {
    "n": "values",
    "t": "i64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_parallel_i64",
  "form": "i64",
  "base": "parallel"
 },
 "capacitorsSeriesF32": {
  "sym": "rm_circuits_capacitors_series_f32",
  "args": [
   {
    "n": "values",
    "t": "f64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_capacitors_series",
   "args": [
    {
     "n": "values",
     "t": "f64s"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "capacitorsSeries"
 },
 "capacitorsSeriesRatio": {
  "args": [
   {
    "n": "values",
    "t": "ratios"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_capacitors_series_ratio",
  "form": "ratio",
  "base": "capacitorsSeries"
 },
 "capacitorsSeriesI64": {
  "args": [
   {
    "n": "values",
    "t": "i64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_capacitors_series_i64",
  "form": "i64",
  "base": "capacitorsSeries"
 },
 "capacitorsParallelF32": {
  "sym": "rm_circuits_capacitors_parallel_f32",
  "args": [
   {
    "n": "values",
    "t": "f64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_capacitors_parallel",
   "args": [
    {
     "n": "values",
     "t": "f64s"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "capacitorsParallel"
 },
 "capacitorsParallelRatio": {
  "args": [
   {
    "n": "values",
    "t": "ratios"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_capacitors_parallel_ratio",
  "form": "ratio",
  "base": "capacitorsParallel"
 },
 "capacitorsParallelI64": {
  "args": [
   {
    "n": "values",
    "t": "i64s"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_capacitors_parallel_i64",
  "form": "i64",
  "base": "capacitorsParallel"
 },
 "voltageDividerF32": {
  "sym": "rm_circuits_voltage_divider_f32",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "rTop",
    "t": "f64"
   },
   {
    "n": "rBottom",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_voltage_divider",
   "args": [
    {
     "n": "vIn",
     "t": "f64"
    },
    {
     "n": "rTop",
     "t": "f64"
    },
    {
     "n": "rBottom",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "voltageDivider"
 },
 "voltageDividerRatio": {
  "args": [
   {
    "n": "vIn",
    "t": "ratio"
   },
   {
    "n": "rTop",
    "t": "ratio"
   },
   {
    "n": "rBottom",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_voltage_divider_ratio",
  "form": "ratio",
  "base": "voltageDivider"
 },
 "voltageDividerI64": {
  "args": [
   {
    "n": "vIn",
    "t": "i64"
   },
   {
    "n": "rTop",
    "t": "i64"
   },
   {
    "n": "rBottom",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_voltage_divider_i64",
  "form": "i64",
  "base": "voltageDivider"
 },
 "currentDividerF32": {
  "sym": "rm_circuits_current_divider_f32",
  "args": [
   {
    "n": "iIn",
    "t": "f64"
   },
   {
    "n": "rBranch",
    "t": "f64"
   },
   {
    "n": "rOther",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_current_divider",
   "args": [
    {
     "n": "iIn",
     "t": "f64"
    },
    {
     "n": "rBranch",
     "t": "f64"
    },
    {
     "n": "rOther",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "currentDivider"
 },
 "currentDividerRatio": {
  "args": [
   {
    "n": "iIn",
    "t": "ratio"
   },
   {
    "n": "rBranch",
    "t": "ratio"
   },
   {
    "n": "rOther",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_current_divider_ratio",
  "form": "ratio",
  "base": "currentDivider"
 },
 "currentDividerI64": {
  "args": [
   {
    "n": "iIn",
    "t": "i64"
   },
   {
    "n": "rBranch",
    "t": "i64"
   },
   {
    "n": "rOther",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_current_divider_i64",
  "form": "i64",
  "base": "currentDivider"
 },
 "voltageDividerLoadedF32": {
  "sym": "rm_circuits_voltage_divider_loaded_f32",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "rTop",
    "t": "f64"
   },
   {
    "n": "rBottom",
    "t": "f64"
   },
   {
    "n": "rLoad",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_voltage_divider_loaded",
   "args": [
    {
     "n": "vIn",
     "t": "f64"
    },
    {
     "n": "rTop",
     "t": "f64"
    },
    {
     "n": "rBottom",
     "t": "f64"
    },
    {
     "n": "rLoad",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "voltageDividerLoaded"
 },
 "voltageDividerLoadedRatio": {
  "args": [
   {
    "n": "vIn",
    "t": "ratio"
   },
   {
    "n": "rTop",
    "t": "ratio"
   },
   {
    "n": "rBottom",
    "t": "ratio"
   },
   {
    "n": "rLoad",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_voltage_divider_loaded_ratio",
  "form": "ratio",
  "base": "voltageDividerLoaded"
 },
 "voltageDividerLoadedI64": {
  "args": [
   {
    "n": "vIn",
    "t": "i64"
   },
   {
    "n": "rTop",
    "t": "i64"
   },
   {
    "n": "rBottom",
    "t": "i64"
   },
   {
    "n": "rLoad",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_voltage_divider_loaded_i64",
  "form": "i64",
  "base": "voltageDividerLoaded"
 },
 "wheatstoneVoltageF32": {
  "sym": "rm_circuits_wheatstone_voltage_f32",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "r1",
    "t": "f64"
   },
   {
    "n": "r2",
    "t": "f64"
   },
   {
    "n": "r3",
    "t": "f64"
   },
   {
    "n": "r4",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_wheatstone_voltage",
   "args": [
    {
     "n": "vIn",
     "t": "f64"
    },
    {
     "n": "r1",
     "t": "f64"
    },
    {
     "n": "r2",
     "t": "f64"
    },
    {
     "n": "r3",
     "t": "f64"
    },
    {
     "n": "r4",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "wheatstoneVoltage"
 },
 "wheatstoneVoltageRatio": {
  "args": [
   {
    "n": "vIn",
    "t": "ratio"
   },
   {
    "n": "r1",
    "t": "ratio"
   },
   {
    "n": "r2",
    "t": "ratio"
   },
   {
    "n": "r3",
    "t": "ratio"
   },
   {
    "n": "r4",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_wheatstone_voltage_ratio",
  "form": "ratio",
  "base": "wheatstoneVoltage"
 },
 "wheatstoneVoltageI64": {
  "args": [
   {
    "n": "vIn",
    "t": "i64"
   },
   {
    "n": "r1",
    "t": "i64"
   },
   {
    "n": "r2",
    "t": "i64"
   },
   {
    "n": "r3",
    "t": "i64"
   },
   {
    "n": "r4",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_wheatstone_voltage_i64",
  "form": "i64",
  "base": "wheatstoneVoltage"
 },
 "wheatstoneUnknownF32": {
  "sym": "rm_circuits_wheatstone_unknown_f32",
  "args": [
   {
    "n": "r1",
    "t": "f64"
   },
   {
    "n": "r2",
    "t": "f64"
   },
   {
    "n": "r3",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_wheatstone_unknown",
   "args": [
    {
     "n": "r1",
     "t": "f64"
    },
    {
     "n": "r2",
     "t": "f64"
    },
    {
     "n": "r3",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "wheatstoneUnknown"
 },
 "wheatstoneUnknownRatio": {
  "args": [
   {
    "n": "r1",
    "t": "ratio"
   },
   {
    "n": "r2",
    "t": "ratio"
   },
   {
    "n": "r3",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_wheatstone_unknown_ratio",
  "form": "ratio",
  "base": "wheatstoneUnknown"
 },
 "wheatstoneUnknownI64": {
  "args": [
   {
    "n": "r1",
    "t": "i64"
   },
   {
    "n": "r2",
    "t": "i64"
   },
   {
    "n": "r3",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_wheatstone_unknown_i64",
  "form": "i64",
  "base": "wheatstoneUnknown"
 },
 "deltaToWyeF32": {
  "sym": "rm_circuits_delta_to_wye_f32",
  "args": [
   {
    "n": "rAb",
    "t": "f64"
   },
   {
    "n": "rBc",
    "t": "f64"
   },
   {
    "n": "rCa",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64sOut",
    "count": 3
   }
  ],
  "plain": {
   "sym": "rm_circuits_delta_to_wye",
   "args": [
    {
     "n": "rAb",
     "t": "f64"
    },
    {
     "n": "rBc",
     "t": "f64"
    },
    {
     "n": "rCa",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64sOut",
     "count": 3
    }
   ]
  },
  "form": "f32",
  "base": "deltaToWye"
 },
 "deltaToWyeRatio": {
  "args": [
   {
    "n": "rAb",
    "t": "ratio"
   },
   {
    "n": "rBc",
    "t": "ratio"
   },
   {
    "n": "rCa",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64sOut",
    "count": 3
   }
  ],
  "sym": "rm_circuits_delta_to_wye_ratio",
  "form": "ratio",
  "base": "deltaToWye"
 },
 "deltaToWyeI64": {
  "args": [
   {
    "n": "rAb",
    "t": "i64"
   },
   {
    "n": "rBc",
    "t": "i64"
   },
   {
    "n": "rCa",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64sOut",
    "count": 3
   }
  ],
  "sym": "rm_circuits_delta_to_wye_i64",
  "form": "i64",
  "base": "deltaToWye"
 },
 "wyeToDeltaF32": {
  "sym": "rm_circuits_wye_to_delta_f32",
  "args": [
   {
    "n": "rA",
    "t": "f64"
   },
   {
    "n": "rB",
    "t": "f64"
   },
   {
    "n": "rC",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64sOut",
    "count": 3
   }
  ],
  "plain": {
   "sym": "rm_circuits_wye_to_delta",
   "args": [
    {
     "n": "rA",
     "t": "f64"
    },
    {
     "n": "rB",
     "t": "f64"
    },
    {
     "n": "rC",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64sOut",
     "count": 3
    }
   ]
  },
  "form": "f32",
  "base": "wyeToDelta"
 },
 "wyeToDeltaRatio": {
  "args": [
   {
    "n": "rA",
    "t": "ratio"
   },
   {
    "n": "rB",
    "t": "ratio"
   },
   {
    "n": "rC",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64sOut",
    "count": 3
   }
  ],
  "sym": "rm_circuits_wye_to_delta_ratio",
  "form": "ratio",
  "base": "wyeToDelta"
 },
 "wyeToDeltaI64": {
  "args": [
   {
    "n": "rA",
    "t": "i64"
   },
   {
    "n": "rB",
    "t": "i64"
   },
   {
    "n": "rC",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64sOut",
    "count": 3
   }
  ],
  "sym": "rm_circuits_wye_to_delta_i64",
  "form": "i64",
  "base": "wyeToDelta"
 },
 "dividerBestPairF32": {
  "sym": "rm_circuits_divider_best_pair_f32",
  "args": [
   {
    "n": "ratio",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "totalMin",
    "t": "f64"
   },
   {
    "n": "totalMax",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "top",
    "t": "f64"
   },
   {
    "n": "bottom",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_divider_best_pair",
   "args": [
    {
     "n": "ratio",
     "t": "f64"
    },
    {
     "n": "series",
     "t": "series"
    },
    {
     "n": "totalMin",
     "t": "f64"
    },
    {
     "n": "totalMax",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "top",
     "t": "f64"
    },
    {
     "n": "bottom",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "dividerBestPair"
 },
 "dividerBestPairRatio": {
  "args": [
   {
    "n": "ratio",
    "t": "ratio"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "totalMin",
    "t": "ratio"
   },
   {
    "n": "totalMax",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "top",
    "t": "f64"
   },
   {
    "n": "bottom",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_divider_best_pair_ratio",
  "form": "ratio",
  "base": "dividerBestPair"
 },
 "dividerBestPairI64": {
  "args": [
   {
    "n": "ratio",
    "t": "i64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "totalMin",
    "t": "i64"
   },
   {
    "n": "totalMax",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "top",
    "t": "f64"
   },
   {
    "n": "bottom",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_divider_best_pair_i64",
  "form": "i64",
  "base": "dividerBestPair"
 },
 "resistorBestPairF32": {
  "sym": "rm_circuits_resistor_best_pair_f32",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "pair"
   }
  ],
  "plain": {
   "sym": "rm_circuits_resistor_best_pair",
   "args": [
    {
     "n": "value",
     "t": "f64"
    },
    {
     "n": "series",
     "t": "series"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "pair"
    }
   ]
  },
  "form": "f32",
  "base": "resistorBestPair"
 },
 "resistorBestPairRatio": {
  "args": [
   {
    "n": "value",
    "t": "ratio"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "pair"
   }
  ],
  "sym": "rm_circuits_resistor_best_pair_ratio",
  "form": "ratio",
  "base": "resistorBestPair"
 },
 "resistorBestPairI64": {
  "args": [
   {
    "n": "value",
    "t": "i64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "pair"
   }
  ],
  "sym": "rm_circuits_resistor_best_pair_i64",
  "form": "i64",
  "base": "resistorBestPair"
 },
 "reactanceCapacitorF32": {
  "sym": "rm_circuits_reactance_capacitor_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_reactance_capacitor",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "capacitanceF",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "reactanceCapacitor"
 },
 "reactanceCapacitorRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "capacitanceF",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_reactance_capacitor_ratio",
  "form": "ratio",
  "base": "reactanceCapacitor"
 },
 "reactanceCapacitorI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "capacitanceF",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_reactance_capacitor_i64",
  "form": "i64",
  "base": "reactanceCapacitor"
 },
 "reactanceInductorF32": {
  "sym": "rm_circuits_reactance_inductor_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_reactance_inductor",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "inductanceH",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "reactanceInductor"
 },
 "reactanceInductorRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "inductanceH",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_reactance_inductor_ratio",
  "form": "ratio",
  "base": "reactanceInductor"
 },
 "reactanceInductorI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "inductanceH",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_reactance_inductor_i64",
  "form": "i64",
  "base": "reactanceInductor"
 },
 "impedanceRlcSeriesF32": {
  "sym": "rm_circuits_impedance_rlc_series_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "impedance"
   }
  ],
  "plain": {
   "sym": "rm_circuits_impedance_rlc_series",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "inductanceH",
     "t": "f64"
    },
    {
     "n": "capacitanceF",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "impedance"
    }
   ]
  },
  "form": "f32",
  "base": "impedanceRlcSeries"
 },
 "impedanceRlcSeriesRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "inductanceH",
    "t": "ratio"
   },
   {
    "n": "capacitanceF",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "impedance"
   }
  ],
  "sym": "rm_circuits_impedance_rlc_series_ratio",
  "form": "ratio",
  "base": "impedanceRlcSeries"
 },
 "impedanceRlcSeriesI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "inductanceH",
    "t": "i64"
   },
   {
    "n": "capacitanceF",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "impedance"
   }
  ],
  "sym": "rm_circuits_impedance_rlc_series_i64",
  "form": "i64",
  "base": "impedanceRlcSeries"
 },
 "impedanceRlcParallelF32": {
  "sym": "rm_circuits_impedance_rlc_parallel_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "impedance"
   }
  ],
  "plain": {
   "sym": "rm_circuits_impedance_rlc_parallel",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "inductanceH",
     "t": "f64"
    },
    {
     "n": "capacitanceF",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "impedance"
    }
   ]
  },
  "form": "f32",
  "base": "impedanceRlcParallel"
 },
 "impedanceRlcParallelRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "inductanceH",
    "t": "ratio"
   },
   {
    "n": "capacitanceF",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "impedance"
   }
  ],
  "sym": "rm_circuits_impedance_rlc_parallel_ratio",
  "form": "ratio",
  "base": "impedanceRlcParallel"
 },
 "impedanceRlcParallelI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "inductanceH",
    "t": "i64"
   },
   {
    "n": "capacitanceF",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "impedance"
   }
  ],
  "sym": "rm_circuits_impedance_rlc_parallel_i64",
  "form": "i64",
  "base": "impedanceRlcParallel"
 },
 "rcTimeConstantF32": {
  "sym": "rm_circuits_rc_time_constant_f32",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_time_constant",
   "args": [
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcTimeConstant"
 },
 "rcTimeConstantRatio": {
  "args": [
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_rc_time_constant_ratio",
  "form": "ratio",
  "base": "rcTimeConstant"
 },
 "rcTimeConstantI64": {
  "args": [
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_rc_time_constant_i64",
  "form": "i64",
  "base": "rcTimeConstant"
 },
 "rlTimeConstantF32": {
  "sym": "rm_circuits_rl_time_constant_f32",
  "args": [
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rl_time_constant",
   "args": [
    {
     "n": "inductanceH",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rlTimeConstant"
 },
 "rlTimeConstantRatio": {
  "args": [
   {
    "n": "inductanceH",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_rl_time_constant_ratio",
  "form": "ratio",
  "base": "rlTimeConstant"
 },
 "rlTimeConstantI64": {
  "args": [
   {
    "n": "inductanceH",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_rl_time_constant_i64",
  "form": "i64",
  "base": "rlTimeConstant"
 },
 "rcChargeVoltageF32": {
  "sym": "rm_circuits_rc_charge_voltage_f32",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   },
   {
    "n": "timeS",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_charge_voltage",
   "args": [
    {
     "n": "vIn",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    },
    {
     "n": "timeS",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcChargeVoltage"
 },
 "rcChargeVoltageRatio": {
  "args": [
   {
    "n": "vIn",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   },
   {
    "n": "timeS",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_charge_voltage_ratio",
  "form": "ratio",
  "base": "rcChargeVoltage"
 },
 "rcChargeVoltageI64": {
  "args": [
   {
    "n": "vIn",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   },
   {
    "n": "timeS",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_charge_voltage_i64",
  "form": "i64",
  "base": "rcChargeVoltage"
 },
 "rcDischargeVoltageF32": {
  "sym": "rm_circuits_rc_discharge_voltage_f32",
  "args": [
   {
    "n": "vStart",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   },
   {
    "n": "timeS",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_discharge_voltage",
   "args": [
    {
     "n": "vStart",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    },
    {
     "n": "timeS",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcDischargeVoltage"
 },
 "rcDischargeVoltageRatio": {
  "args": [
   {
    "n": "vStart",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   },
   {
    "n": "timeS",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_discharge_voltage_ratio",
  "form": "ratio",
  "base": "rcDischargeVoltage"
 },
 "rcDischargeVoltageI64": {
  "args": [
   {
    "n": "vStart",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   },
   {
    "n": "timeS",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_discharge_voltage_i64",
  "form": "i64",
  "base": "rcDischargeVoltage"
 },
 "rcTimeToVoltageF32": {
  "sym": "rm_circuits_rc_time_to_voltage_f32",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   },
   {
    "n": "vTarget",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_time_to_voltage",
   "args": [
    {
     "n": "vIn",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    },
    {
     "n": "vTarget",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcTimeToVoltage"
 },
 "rcTimeToVoltageRatio": {
  "args": [
   {
    "n": "vIn",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   },
   {
    "n": "vTarget",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_time_to_voltage_ratio",
  "form": "ratio",
  "base": "rcTimeToVoltage"
 },
 "rcTimeToVoltageI64": {
  "args": [
   {
    "n": "vIn",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   },
   {
    "n": "vTarget",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_time_to_voltage_i64",
  "form": "i64",
  "base": "rcTimeToVoltage"
 },
 "rcCutoffHzF32": {
  "sym": "rm_circuits_rc_cutoff_hz_f32",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_cutoff_hz",
   "args": [
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcCutoffHz"
 },
 "rcCutoffHzRatio": {
  "args": [
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_cutoff_hz_ratio",
  "form": "ratio",
  "base": "rcCutoffHz"
 },
 "rcCutoffHzI64": {
  "args": [
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_cutoff_hz_i64",
  "form": "i64",
  "base": "rcCutoffHz"
 },
 "rlCutoffHzF32": {
  "sym": "rm_circuits_rl_cutoff_hz_f32",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rl_cutoff_hz",
   "args": [
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "inductanceH",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rlCutoffHz"
 },
 "rlCutoffHzRatio": {
  "args": [
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "inductanceH",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rl_cutoff_hz_ratio",
  "form": "ratio",
  "base": "rlCutoffHz"
 },
 "rlCutoffHzI64": {
  "args": [
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "inductanceH",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rl_cutoff_hz_i64",
  "form": "i64",
  "base": "rlCutoffHz"
 },
 "rcLowpassGainF32": {
  "sym": "rm_circuits_rc_lowpass_gain_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_lowpass_gain",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcLowpassGain"
 },
 "rcLowpassGainRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_lowpass_gain_ratio",
  "form": "ratio",
  "base": "rcLowpassGain"
 },
 "rcLowpassGainI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_lowpass_gain_i64",
  "form": "i64",
  "base": "rcLowpassGain"
 },
 "rcHighpassGainF32": {
  "sym": "rm_circuits_rc_highpass_gain_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_highpass_gain",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcHighpassGain"
 },
 "rcHighpassGainRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_highpass_gain_ratio",
  "form": "ratio",
  "base": "rcHighpassGain"
 },
 "rcHighpassGainI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_highpass_gain_i64",
  "form": "i64",
  "base": "rcHighpassGain"
 },
 "rcLowpassPhaseRadF32": {
  "sym": "rm_circuits_rc_lowpass_phase_rad_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_lowpass_phase_rad",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcLowpassPhaseRad"
 },
 "rcLowpassPhaseRadRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_lowpass_phase_rad_ratio",
  "form": "ratio",
  "base": "rcLowpassPhaseRad"
 },
 "rcLowpassPhaseRadI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_lowpass_phase_rad_i64",
  "form": "i64",
  "base": "rcLowpassPhaseRad"
 },
 "rcHighpassPhaseRadF32": {
  "sym": "rm_circuits_rc_highpass_phase_rad_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_highpass_phase_rad",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcHighpassPhaseRad"
 },
 "rcHighpassPhaseRadRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "c",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_highpass_phase_rad_ratio",
  "form": "ratio",
  "base": "rcHighpassPhaseRad"
 },
 "rcHighpassPhaseRadI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "c",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_highpass_phase_rad_i64",
  "form": "i64",
  "base": "rcHighpassPhaseRad"
 },
 "lcResonanceHzF32": {
  "sym": "rm_circuits_lc_resonance_hz_f32",
  "args": [
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_lc_resonance_hz",
   "args": [
    {
     "n": "inductanceH",
     "t": "f64"
    },
    {
     "n": "capacitanceF",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "lcResonanceHz"
 },
 "lcResonanceHzRatio": {
  "args": [
   {
    "n": "inductanceH",
    "t": "ratio"
   },
   {
    "n": "capacitanceF",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_lc_resonance_hz_ratio",
  "form": "ratio",
  "base": "lcResonanceHz"
 },
 "lcResonanceHzI64": {
  "args": [
   {
    "n": "inductanceH",
    "t": "i64"
   },
   {
    "n": "capacitanceF",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_lc_resonance_hz_i64",
  "form": "i64",
  "base": "lcResonanceHz"
 },
 "qualityFactorSeriesF32": {
  "sym": "rm_circuits_quality_factor_series_f32",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_quality_factor_series",
   "args": [
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "inductanceH",
     "t": "f64"
    },
    {
     "n": "capacitanceF",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "qualityFactorSeries"
 },
 "qualityFactorSeriesRatio": {
  "args": [
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "inductanceH",
    "t": "ratio"
   },
   {
    "n": "capacitanceF",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_quality_factor_series_ratio",
  "form": "ratio",
  "base": "qualityFactorSeries"
 },
 "qualityFactorSeriesI64": {
  "args": [
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "inductanceH",
    "t": "i64"
   },
   {
    "n": "capacitanceF",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_quality_factor_series_i64",
  "form": "i64",
  "base": "qualityFactorSeries"
 },
 "qualityFactorParallelF32": {
  "sym": "rm_circuits_quality_factor_parallel_f32",
  "args": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "capacitanceF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_quality_factor_parallel",
   "args": [
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "inductanceH",
     "t": "f64"
    },
    {
     "n": "capacitanceF",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "qualityFactorParallel"
 },
 "qualityFactorParallelRatio": {
  "args": [
   {
    "n": "r",
    "t": "ratio"
   },
   {
    "n": "inductanceH",
    "t": "ratio"
   },
   {
    "n": "capacitanceF",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_quality_factor_parallel_ratio",
  "form": "ratio",
  "base": "qualityFactorParallel"
 },
 "qualityFactorParallelI64": {
  "args": [
   {
    "n": "r",
    "t": "i64"
   },
   {
    "n": "inductanceH",
    "t": "i64"
   },
   {
    "n": "capacitanceF",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_quality_factor_parallel_i64",
  "form": "i64",
  "base": "qualityFactorParallel"
 },
 "bandwidthHzF32": {
  "sym": "rm_circuits_bandwidth_hz_f32",
  "args": [
   {
    "n": "centerHz",
    "t": "f64"
   },
   {
    "n": "q",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_bandwidth_hz",
   "args": [
    {
     "n": "centerHz",
     "t": "f64"
    },
    {
     "n": "q",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "bandwidthHz"
 },
 "bandwidthHzRatio": {
  "args": [
   {
    "n": "centerHz",
    "t": "ratio"
   },
   {
    "n": "q",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_bandwidth_hz_ratio",
  "form": "ratio",
  "base": "bandwidthHz"
 },
 "bandwidthHzI64": {
  "args": [
   {
    "n": "centerHz",
    "t": "i64"
   },
   {
    "n": "q",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_bandwidth_hz_i64",
  "form": "i64",
  "base": "bandwidthHz"
 },
 "capacitorEnergyJF32": {
  "sym": "rm_circuits_capacitor_energy_j_f32",
  "args": [
   {
    "n": "capacitanceF",
    "t": "f64"
   },
   {
    "n": "voltage",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_capacitor_energy_j",
   "args": [
    {
     "n": "capacitanceF",
     "t": "f64"
    },
    {
     "n": "voltage",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "capacitorEnergyJ"
 },
 "capacitorEnergyJRatio": {
  "args": [
   {
    "n": "capacitanceF",
    "t": "ratio"
   },
   {
    "n": "voltage",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_capacitor_energy_j_ratio",
  "form": "ratio",
  "base": "capacitorEnergyJ"
 },
 "capacitorEnergyJI64": {
  "args": [
   {
    "n": "capacitanceF",
    "t": "i64"
   },
   {
    "n": "voltage",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_capacitor_energy_j_i64",
  "form": "i64",
  "base": "capacitorEnergyJ"
 },
 "inductorEnergyJF32": {
  "sym": "rm_circuits_inductor_energy_j_f32",
  "args": [
   {
    "n": "inductanceH",
    "t": "f64"
   },
   {
    "n": "current",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_inductor_energy_j",
   "args": [
    {
     "n": "inductanceH",
     "t": "f64"
    },
    {
     "n": "current",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "inductorEnergyJ"
 },
 "inductorEnergyJRatio": {
  "args": [
   {
    "n": "inductanceH",
    "t": "ratio"
   },
   {
    "n": "current",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_inductor_energy_j_ratio",
  "form": "ratio",
  "base": "inductorEnergyJ"
 },
 "inductorEnergyJI64": {
  "args": [
   {
    "n": "inductanceH",
    "t": "i64"
   },
   {
    "n": "current",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_inductor_energy_j_i64",
  "form": "i64",
  "base": "inductorEnergyJ"
 },
 "rcPairForCutoffF32": {
  "sym": "rm_circuits_rc_pair_for_cutoff_f32",
  "args": [
   {
    "n": "frequencyHz",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "cMinF",
    "t": "f64"
   },
   {
    "n": "cMaxF",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_rc_pair_for_cutoff",
   "args": [
    {
     "n": "frequencyHz",
     "t": "f64"
    },
    {
     "n": "series",
     "t": "series"
    },
    {
     "n": "cMinF",
     "t": "f64"
    },
    {
     "n": "cMaxF",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "r",
     "t": "f64"
    },
    {
     "n": "c",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "rcPairForCutoff"
 },
 "rcPairForCutoffRatio": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "ratio"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "cMinF",
    "t": "ratio"
   },
   {
    "n": "cMaxF",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_pair_for_cutoff_ratio",
  "form": "ratio",
  "base": "rcPairForCutoff"
 },
 "rcPairForCutoffI64": {
  "args": [
   {
    "n": "frequencyHz",
    "t": "i64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "cMinF",
    "t": "i64"
   },
   {
    "n": "cMaxF",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "r",
    "t": "f64"
   },
   {
    "n": "c",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_rc_pair_for_cutoff_i64",
  "form": "i64",
  "base": "rcPairForCutoff"
 },
 "eSeriesBelowF32": {
  "sym": "rm_circuits_e_series_below_f32",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_e_series_below",
   "args": [
    {
     "n": "value",
     "t": "f64"
    },
    {
     "n": "series",
     "t": "series"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "eSeriesBelow"
 },
 "eSeriesBelowRatio": {
  "args": [
   {
    "n": "value",
    "t": "ratio"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_e_series_below_ratio",
  "form": "ratio",
  "base": "eSeriesBelow"
 },
 "eSeriesBelowI64": {
  "args": [
   {
    "n": "value",
    "t": "i64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_e_series_below_i64",
  "form": "i64",
  "base": "eSeriesBelow"
 },
 "eSeriesAboveF32": {
  "sym": "rm_circuits_e_series_above_f32",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_e_series_above",
   "args": [
    {
     "n": "value",
     "t": "f64"
    },
    {
     "n": "series",
     "t": "series"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "eSeriesAbove"
 },
 "eSeriesAboveRatio": {
  "args": [
   {
    "n": "value",
    "t": "ratio"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_e_series_above_ratio",
  "form": "ratio",
  "base": "eSeriesAbove"
 },
 "eSeriesAboveI64": {
  "args": [
   {
    "n": "value",
    "t": "i64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_e_series_above_i64",
  "form": "i64",
  "base": "eSeriesAbove"
 },
 "nearestESeriesF32": {
  "sym": "rm_circuits_nearest_e_series_f32",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_nearest_e_series",
   "args": [
    {
     "n": "value",
     "t": "f64"
    },
    {
     "n": "series",
     "t": "series"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "nearestESeries"
 },
 "nearestESeriesRatio": {
  "args": [
   {
    "n": "value",
    "t": "ratio"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_nearest_e_series_ratio",
  "form": "ratio",
  "base": "nearestESeries"
 },
 "nearestESeriesI64": {
  "args": [
   {
    "n": "value",
    "t": "i64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_nearest_e_series_i64",
  "form": "i64",
  "base": "nearestESeries"
 },
 "isESeriesRatio": {
  "args": [
   {
    "n": "value",
    "t": "ratio"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "bool"
   }
  ],
  "sym": "rm_circuits_is_e_series_ratio",
  "form": "ratio",
  "base": "isESeries"
 },
 "isESeriesI64": {
  "args": [
   {
    "n": "value",
    "t": "i64"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "bool"
   }
  ],
  "sym": "rm_circuits_is_e_series_i64",
  "form": "i64",
  "base": "isESeries"
 },
 "seriesTolerancePercentF32": {
  "sym": "rm_circuits_series_tolerance_percent_f32",
  "args": [
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_series_tolerance_percent",
   "args": [
    {
     "n": "series",
     "t": "series"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "seriesTolerancePercent"
 },
 "toleranceF32": {
  "sym": "rm_circuits_tolerance_f32",
  "args": [
   {
    "n": "value",
    "t": "f64"
   },
   {
    "n": "percent",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "measured"
   }
  ],
  "plain": {
   "sym": "rm_circuits_tolerance",
   "args": [
    {
     "n": "value",
     "t": "f64"
    },
    {
     "n": "percent",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "measured"
    }
   ]
  },
  "form": "f32",
  "base": "tolerance"
 },
 "toleranceRatio": {
  "args": [
   {
    "n": "value",
    "t": "ratio"
   },
   {
    "n": "percent",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "measured"
   }
  ],
  "sym": "rm_circuits_tolerance_ratio",
  "form": "ratio",
  "base": "tolerance"
 },
 "toleranceI64": {
  "args": [
   {
    "n": "value",
    "t": "i64"
   },
   {
    "n": "percent",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "measured"
   }
  ],
  "sym": "rm_circuits_tolerance_i64",
  "form": "i64",
  "base": "tolerance"
 },
 "ledResistorFromESeriesF32": {
  "sym": "rm_circuits_led_resistor_from_e_series_f32",
  "args": [
   {
    "n": "vSupply",
    "t": "f64"
   },
   {
    "n": "vForward",
    "t": "f64"
   },
   {
    "n": "currentA",
    "t": "f64"
   },
   {
    "n": "ledsInSeries",
    "t": "u32"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ledchoice"
   }
  ],
  "plain": {
   "sym": "rm_circuits_led_resistor_from_e_series",
   "args": [
    {
     "n": "vSupply",
     "t": "f64"
    },
    {
     "n": "vForward",
     "t": "f64"
    },
    {
     "n": "currentA",
     "t": "f64"
    },
    {
     "n": "ledsInSeries",
     "t": "u32"
    },
    {
     "n": "series",
     "t": "series"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "ledchoice"
    }
   ]
  },
  "form": "f32",
  "base": "ledResistorFromESeries"
 },
 "ledResistorFromESeriesRatio": {
  "args": [
   {
    "n": "vSupply",
    "t": "ratio"
   },
   {
    "n": "vForward",
    "t": "ratio"
   },
   {
    "n": "currentA",
    "t": "ratio"
   },
   {
    "n": "ledsInSeries",
    "t": "u32"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ledchoice"
   }
  ],
  "sym": "rm_circuits_led_resistor_from_e_series_ratio",
  "form": "ratio",
  "base": "ledResistorFromESeries"
 },
 "ledResistorFromESeriesI64": {
  "args": [
   {
    "n": "vSupply",
    "t": "i64"
   },
   {
    "n": "vForward",
    "t": "i64"
   },
   {
    "n": "currentA",
    "t": "i64"
   },
   {
    "n": "ledsInSeries",
    "t": "u32"
   },
   {
    "n": "series",
    "t": "series"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ledchoice"
   }
  ],
  "sym": "rm_circuits_led_resistor_from_e_series_i64",
  "form": "i64",
  "base": "ledResistorFromESeries"
 },
 "dividerFromESeriesF32": {
  "sym": "rm_circuits_divider_from_e_series_f32",
  "args": [
   {
    "n": "vIn",
    "t": "f64"
   },
   {
    "n": "vOut",
    "t": "f64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "totalMin",
    "t": "f64"
   },
   {
    "n": "totalMax",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "dividerchoice"
   }
  ],
  "plain": {
   "sym": "rm_circuits_divider_from_e_series",
   "args": [
    {
     "n": "vIn",
     "t": "f64"
    },
    {
     "n": "vOut",
     "t": "f64"
    },
    {
     "n": "series",
     "t": "series"
    },
    {
     "n": "totalMin",
     "t": "f64"
    },
    {
     "n": "totalMax",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "dividerchoice"
    }
   ]
  },
  "form": "f32",
  "base": "dividerFromESeries"
 },
 "dividerFromESeriesRatio": {
  "args": [
   {
    "n": "vIn",
    "t": "ratio"
   },
   {
    "n": "vOut",
    "t": "ratio"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "totalMin",
    "t": "ratio"
   },
   {
    "n": "totalMax",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "dividerchoice"
   }
  ],
  "sym": "rm_circuits_divider_from_e_series_ratio",
  "form": "ratio",
  "base": "dividerFromESeries"
 },
 "dividerFromESeriesI64": {
  "args": [
   {
    "n": "vIn",
    "t": "i64"
   },
   {
    "n": "vOut",
    "t": "i64"
   },
   {
    "n": "series",
    "t": "series"
   },
   {
    "n": "totalMin",
    "t": "i64"
   },
   {
    "n": "totalMax",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "dividerchoice"
   }
  ],
  "sym": "rm_circuits_divider_from_e_series_i64",
  "form": "i64",
  "base": "dividerFromESeries"
 },
 "awgDiameterMmF32": {
  "sym": "rm_circuits_awg_diameter_mm_f32",
  "args": [
   {
    "n": "gauge",
    "t": "i32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_awg_diameter_mm",
   "args": [
    {
     "n": "gauge",
     "t": "i32"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "awgDiameterMm"
 },
 "awgAreaMm2F32": {
  "sym": "rm_circuits_awg_area_mm2_f32",
  "args": [
   {
    "n": "gauge",
    "t": "i32"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_awg_area_mm2",
   "args": [
    {
     "n": "gauge",
     "t": "i32"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "awgAreaMm2"
 },
 "awgFromDiameterMmF32": {
  "sym": "rm_circuits_awg_from_diameter_mm_f32",
  "args": [
   {
    "n": "diameterMm",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_awg_from_diameter_mm",
   "args": [
    {
     "n": "diameterMm",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "awgFromDiameterMm"
 },
 "awgFromDiameterMmRatio": {
  "args": [
   {
    "n": "diameterMm",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_awg_from_diameter_mm_ratio",
  "form": "ratio",
  "base": "awgFromDiameterMm"
 },
 "awgFromDiameterMmI64": {
  "args": [
   {
    "n": "diameterMm",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "sym": "rm_circuits_awg_from_diameter_mm_i64",
  "form": "i64",
  "base": "awgFromDiameterMm"
 },
 "wireResistanceF32": {
  "sym": "rm_circuits_wire_resistance_f32",
  "args": [
   {
    "n": "lengthM",
    "t": "f64"
   },
   {
    "n": "areaM2",
    "t": "f64"
   },
   {
    "n": "resistivityOhmM",
    "t": "f64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "f64"
   }
  ],
  "plain": {
   "sym": "rm_circuits_wire_resistance",
   "args": [
    {
     "n": "lengthM",
     "t": "f64"
    },
    {
     "n": "areaM2",
     "t": "f64"
    },
    {
     "n": "resistivityOhmM",
     "t": "f64"
    }
   ],
   "outs": [
    {
     "n": "out",
     "t": "f64"
    }
   ]
  },
  "form": "f32",
  "base": "wireResistance"
 },
 "wireResistanceRatio": {
  "args": [
   {
    "n": "lengthM",
    "t": "ratio"
   },
   {
    "n": "areaM2",
    "t": "ratio"
   },
   {
    "n": "resistivityOhmM",
    "t": "ratio"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_wire_resistance_ratio",
  "form": "ratio",
  "base": "wireResistance"
 },
 "wireResistanceI64": {
  "args": [
   {
    "n": "lengthM",
    "t": "i64"
   },
   {
    "n": "areaM2",
    "t": "i64"
   },
   {
    "n": "resistivityOhmM",
    "t": "i64"
   }
  ],
  "outs": [
   {
    "n": "out",
    "t": "ratio"
   }
  ],
  "sym": "rm_circuits_wire_resistance_i64",
  "form": "i64",
  "base": "wireResistance"
 }
};
