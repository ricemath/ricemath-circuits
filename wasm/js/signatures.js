// signatures.js: the call table of @ricemath/circuits. Written by tools/gen_wasm.py. Do not edit by hand.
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
 }
};
