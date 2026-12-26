/* Helpers of the R package: arguments from R to C, results from C to R, errors as R conditions. */
#ifndef RM_R_CORE_H
#define RM_R_CORE_H

#include <R.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>
#include <stddef.h>
#include <stdint.h>

#include "ricemath_circuits.h"

SEXP rm_set_env(SEXP env);
void rm_fail(int32_t status, const rm_circuits_detail_t *detail);
void rm_fail_text(int32_t status, const char *name, const char *reason);

double rm_num(SEXP x, const char *name);
double rm_uint(SEXP x, const char *name, double max);
double rm_int(SEXP x, const char *name);
int32_t rm_series(SEXP x, const char *name);
rm_circuits_measured_t rm_measured(SEXP x, const char *name);
const double *rm_doubles(SEXP x, const char *name, size_t *n);
const uint64_t *rm_u64s(SEXP x, const char *name, size_t *n);
const int32_t *rm_colors_in(SEXP x, const char *name, size_t *n);
const rm_circuits_measured_t *rm_measureds(SEXP x, const char *name, size_t *n);
const uint8_t *rm_text(SEXP x, const char *name, size_t *n);
void rm_group(SEXP x, size_t count, const double **values, const double **std_devs, const double **correlation);
size_t rm_band_count(size_t bands);

SEXP rm_out_measured(const rm_circuits_measured_t *v);
SEXP rm_out_uncertain(const rm_circuits_uncertain_t *v);
SEXP rm_out_uncertains(const rm_circuits_uncertain_t *v, size_t n);
SEXP rm_out_astable(const rm_circuits_astable555_t *v);
SEXP rm_out_ledchoice(const rm_circuits_led_resistor_choice_t *v);
SEXP rm_out_dividerchoice(const rm_circuits_divider_choice_t *v);
SEXP rm_out_wiredrop(const rm_circuits_wire_voltage_drop_t *v);
SEXP rm_out_impedance(const rm_circuits_impedance_t *v);
SEXP rm_out_pair(const rm_circuits_pair_t *v);
SEXP rm_out_rcolors(const rm_circuits_resistor_colors_t *v);
SEXP rm_out_doubles(const double *v, size_t n);
SEXP rm_out_colors(const int32_t *v, size_t n);
void rm_names(SEXP list, int n, ...);

#endif
