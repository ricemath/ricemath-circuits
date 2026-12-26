/* Helpers of the R package. An R value is checked here before it goes to the C library; a check or a
 * C status that fails becomes an R condition (class ricemath_circuits_error) through .rm_signal(). */
#include <math.h>
#include <stdarg.h>
#include <string.h>

#include "core.h"

static const char *const SERIES[] = {"E3", "E6", "E12", "E24", "E48", "E96", "E192"};
static const char *const COLORS[] = {"black", "brown", "red", "orange", "yellow", "green", "blue", "violet",
                                     "grey", "white", "gold", "silver", "none"};
static const char *const WARNINGS[] = {"none", "near_limit", "outside_calibration"};
static const char *const PAIR_KINDS[] = {"single", "series", "parallel"};
#define COUNT(a) (sizeof(a) / sizeof((a)[0]))

static SEXP rm_env = NULL;

SEXP rm_set_env(SEXP env) {
  if (rm_env == NULL) {
    rm_env = env;
    R_PreserveObject(rm_env);
  }
  return R_NilValue;
}

void rm_fail_text(int32_t status, const char *name, const char *reason) {
  SEXP call = PROTECT(lang4(install(".rm_signal"), ScalarInteger(status), mkString(name), mkString(reason)));
  eval(call, rm_env == NULL ? R_GlobalEnv : rm_env);
  UNPROTECT(1);
  error("%s: %s", name, reason); /* not reached: .rm_signal stops */
}

void rm_fail(int32_t status, const rm_circuits_detail_t *detail) {
  char name[33], reason[97];
  memcpy(name, detail->argument, 32);
  name[32] = '\0';
  memcpy(reason, detail->reason, 96);
  reason[96] = '\0';
  rm_fail_text(status, name, reason);
}

static int is_number(SEXP x) { return (TYPEOF(x) == REALSXP || TYPEOF(x) == INTSXP) && XLENGTH(x) == 1; }

double rm_num(SEXP x, const char *name) {
  if (!is_number(x)) rm_fail_text(RM_CIRCUITS_INVALID, name, "must be one number");
  return TYPEOF(x) == INTSXP ? (INTEGER(x)[0] == NA_INTEGER ? NA_REAL : (double)INTEGER(x)[0]) : REAL(x)[0];
}

double rm_int(SEXP x, const char *name) {
  if (!is_number(x)) rm_fail_text(RM_CIRCUITS_INVALID, name, "must be an integer");
  double v = rm_num(x, name);
  if (!isfinite(v) || v != floor(v)) rm_fail_text(RM_CIRCUITS_INVALID, name, "must be an integer");
  if (v < -2147483648.0 || v > 2147483647.0) rm_fail_text(RM_CIRCUITS_OVERFLOW, name, "must be from -2147483648 to 2147483647");
  return v;
}

double rm_uint(SEXP x, const char *name, double max) {
  if (!is_number(x)) rm_fail_text(RM_CIRCUITS_INVALID, name, "must be an integer");
  double v = rm_num(x, name);
  if (!isfinite(v) || v != floor(v)) rm_fail_text(RM_CIRCUITS_INVALID, name, "must be an integer");
  if (v < 0.0 || v > max) {
    char text[64];
    snprintf(text, sizeof text, "must be from 0 to %.0f", max);
    rm_fail_text(RM_CIRCUITS_OVERFLOW, name, text);
  }
  return v;
}

static int index_of(SEXP x, const char *name, const char *const *table, size_t n, const char *what) {
  if (TYPEOF(x) != STRSXP || XLENGTH(x) != 1 || STRING_ELT(x, 0) == NA_STRING)
    rm_fail_text(RM_CIRCUITS_INVALID, name, what);
  const char *text = CHAR(STRING_ELT(x, 0));
  for (size_t i = 0; i < n; i++)
    if (strcmp(text, table[i]) == 0) return (int)i;
  rm_fail_text(RM_CIRCUITS_INVALID, name, what);
  return -1;
}

int32_t rm_series(SEXP x, const char *name) {
  return index_of(x, name, SERIES, COUNT(SERIES), "must be one of E3, E6, E12, E24, E48, E96, E192");
}

rm_circuits_measured_t rm_measured(SEXP x, const char *name) {
  rm_circuits_measured_t m;
  if ((TYPEOF(x) != REALSXP && TYPEOF(x) != INTSXP) || XLENGTH(x) != 2)
    rm_fail_text(RM_CIRCUITS_INVALID, name, "must be a pair c(value, std_dev)");
  m.value = TYPEOF(x) == INTSXP ? (double)INTEGER(x)[0] : REAL(x)[0];
  m.std_dev = TYPEOF(x) == INTSXP ? (double)INTEGER(x)[1] : REAL(x)[1];
  return m;
}

const double *rm_doubles(SEXP x, const char *name, size_t *n) {
  static const double empty[1] = {0.0};
  if (TYPEOF(x) == INTSXP) {
    size_t len = (size_t)XLENGTH(x);
    double *out = (double *)R_alloc(len + 1, sizeof(double));
    for (size_t i = 0; i < len; i++) out[i] = INTEGER(x)[i] == NA_INTEGER ? NA_REAL : (double)INTEGER(x)[i];
    *n = len;
    return out;
  }
  if (TYPEOF(x) != REALSXP) rm_fail_text(RM_CIRCUITS_INVALID, name, "must be a numeric vector");
  *n = (size_t)XLENGTH(x);
  return *n == 0 ? empty : REAL(x);
}

const uint64_t *rm_u64s(SEXP x, const char *name, size_t *n) {
  size_t len = 0;
  const double *in = rm_doubles(x, name, &len);
  uint64_t *out = (uint64_t *)R_alloc(len + 1, sizeof(uint64_t));
  for (size_t i = 0; i < len; i++) {
    if (!isfinite(in[i]) || in[i] != floor(in[i])) rm_fail_text(RM_CIRCUITS_INVALID, name, "must be integers");
    if (in[i] < 0.0 || in[i] > 9007199254740992.0) rm_fail_text(RM_CIRCUITS_OVERFLOW, name, "must be from 0 to 9007199254740992");
    out[i] = (uint64_t)in[i];
  }
  *n = len;
  return out;
}

const int32_t *rm_colors_in(SEXP x, const char *name, size_t *n) {
  if (TYPEOF(x) != STRSXP) rm_fail_text(RM_CIRCUITS_INVALID, name, "must be a character vector of colour names");
  size_t len = (size_t)XLENGTH(x);
  int32_t *out = (int32_t *)R_alloc(len + 1, sizeof(int32_t));
  for (size_t i = 0; i < len; i++) {
    SEXP one = PROTECT(ScalarString(STRING_ELT(x, (R_xlen_t)i)));
    out[i] = index_of(one, name, COLORS, COUNT(COLORS), "must be colour names such as red, or none");
    UNPROTECT(1);
  }
  *n = len;
  return out;
}

const rm_circuits_measured_t *rm_measureds(SEXP x, const char *name, size_t *n) {
  size_t len;
  rm_circuits_measured_t *out;
  if (TYPEOF(x) == VECSXP) {
    len = (size_t)XLENGTH(x);
    out = (rm_circuits_measured_t *)R_alloc(len + 1, sizeof(rm_circuits_measured_t));
    for (size_t i = 0; i < len; i++) out[i] = rm_measured(VECTOR_ELT(x, (R_xlen_t)i), name);
  } else if (TYPEOF(x) == REALSXP && isMatrix(x) && INTEGER(getAttrib(x, R_DimSymbol))[1] == 2) {
    len = (size_t)INTEGER(getAttrib(x, R_DimSymbol))[0];
    out = (rm_circuits_measured_t *)R_alloc(len + 1, sizeof(rm_circuits_measured_t));
    for (size_t i = 0; i < len; i++) {
      out[i].value = REAL(x)[i];
      out[i].std_dev = REAL(x)[i + len];
    }
  } else {
    rm_fail_text(RM_CIRCUITS_INVALID, name, "must be a list of pairs or a matrix with two columns");
    return NULL;
  }
  *n = len;
  return out;
}

const uint8_t *rm_text(SEXP x, const char *name, size_t *n) {
  if (TYPEOF(x) != STRSXP || XLENGTH(x) != 1 || STRING_ELT(x, 0) == NA_STRING)
    rm_fail_text(RM_CIRCUITS_INVALID, name, "must be one string");
  const char *text = CHAR(STRING_ELT(x, 0));
  *n = strlen(text);
  return (const uint8_t *)text;
}

void rm_group(SEXP x, size_t count, const double **values, const double **std_devs, const double **correlation) {
  if (TYPEOF(x) != VECSXP || XLENGTH(x) != 3) rm_fail_text(RM_CIRCUITS_INVALID, "values", "must be a list");
  size_t n = 0;
  *values = rm_doubles(VECTOR_ELT(x, 0), "values", &n);
  if (n != count) {
    char text[48];
    snprintf(text, sizeof text, "must have %zu items", count);
    rm_fail_text(RM_CIRCUITS_LENGTH, "values", text);
  }
  *std_devs = rm_doubles(VECTOR_ELT(x, 1), "std_devs", &n);
  if (n != count) {
    char text[48];
    snprintf(text, sizeof text, "must have %zu items", count);
    rm_fail_text(RM_CIRCUITS_LENGTH, "std_devs", text);
  }
  if (VECTOR_ELT(x, 2) == R_NilValue) {
    *correlation = NULL;
  } else {
    *correlation = rm_doubles(VECTOR_ELT(x, 2), "correlation", &n);
    if (n != count * count) {
      char text[48];
      snprintf(text, sizeof text, "must have %zu items", count * count);
      rm_fail_text(RM_CIRCUITS_LENGTH, "correlation", text);
    }
  }
}

size_t rm_band_count(size_t bands) {
  if (bands > 8) rm_fail_text(RM_CIRCUITS_INVALID, "bands", "must be 3, 4 or 5");
  return bands;
}

void rm_names(SEXP list, int n, ...) {
  va_list args;
  va_start(args, n);
  SEXP names = PROTECT(allocVector(STRSXP, n));
  for (int i = 0; i < n; i++) SET_STRING_ELT(names, i, mkChar(va_arg(args, const char *)));
  setAttrib(list, R_NamesSymbol, names);
  UNPROTECT(1);
  va_end(args);
}

SEXP rm_out_measured(const rm_circuits_measured_t *v) {
  SEXP out = PROTECT(allocVector(REALSXP, 2));
  REAL(out)[0] = v->value;
  REAL(out)[1] = v->std_dev;
  UNPROTECT(1);
  return out;
}

SEXP rm_out_uncertain(const rm_circuits_uncertain_t *v) {
  SEXP out = PROTECT(allocVector(VECSXP, 3));
  SET_VECTOR_ELT(out, 0, ScalarReal(v->value));
  SET_VECTOR_ELT(out, 1, ScalarReal(v->std_dev));
  SET_VECTOR_ELT(out, 2, mkString(v->warning >= 0 && v->warning < 3 ? WARNINGS[v->warning] : "none"));
  rm_names(out, 3, "value", "std_dev", "warning");
  UNPROTECT(1);
  return out;
}

SEXP rm_out_uncertains(const rm_circuits_uncertain_t *v, size_t n) {
  SEXP out = PROTECT(allocVector(VECSXP, (R_xlen_t)n));
  for (size_t i = 0; i < n; i++) SET_VECTOR_ELT(out, (R_xlen_t)i, rm_out_uncertain(&v[i]));
  UNPROTECT(1);
  return out;
}

SEXP rm_out_astable(const rm_circuits_astable555_t *v) {
  SEXP out = PROTECT(allocVector(REALSXP, 5));
  REAL(out)[0] = v->time_high_s;
  REAL(out)[1] = v->time_low_s;
  REAL(out)[2] = v->period_s;
  REAL(out)[3] = v->frequency_hz;
  REAL(out)[4] = v->duty;
  rm_names(out, 5, "time_high_s", "time_low_s", "period_s", "frequency_hz", "duty");
  UNPROTECT(1);
  return out;
}

SEXP rm_out_ledchoice(const rm_circuits_led_resistor_choice_t *v) {
  SEXP out = PROTECT(allocVector(REALSXP, 7));
  REAL(out)[0] = v->exact_ohm;
  REAL(out)[1] = v->resistor_ohm;
  REAL(out)[2] = v->real_current_a;
  REAL(out)[3] = v->resistor_power_w;
  REAL(out)[4] = v->led_power_w;
  REAL(out)[5] = v->supply_power_w;
  REAL(out)[6] = v->efficiency;
  rm_names(out, 7, "exact_ohm", "resistor_ohm", "real_current_a", "resistor_power_w", "led_power_w",
           "supply_power_w", "efficiency");
  UNPROTECT(1);
  return out;
}

SEXP rm_out_dividerchoice(const rm_circuits_divider_choice_t *v) {
  SEXP out = PROTECT(allocVector(REALSXP, 8));
  REAL(out)[0] = v->r_top;
  REAL(out)[1] = v->r_bottom;
  REAL(out)[2] = v->real_v_out;
  REAL(out)[3] = v->error_percent;
  REAL(out)[4] = v->current_a;
  REAL(out)[5] = v->power_top_w;
  REAL(out)[6] = v->power_bottom_w;
  REAL(out)[7] = v->source_resistance_ohm;
  rm_names(out, 8, "r_top", "r_bottom", "real_v_out", "error_percent", "current_a", "power_top_w",
           "power_bottom_w", "source_resistance_ohm");
  UNPROTECT(1);
  return out;
}

SEXP rm_out_wiredrop(const rm_circuits_wire_voltage_drop_t *v) {
  SEXP out = PROTECT(allocVector(REALSXP, 5));
  REAL(out)[0] = v->resistance_ohm;
  REAL(out)[1] = v->drop_v;
  REAL(out)[2] = v->drop_percent;
  REAL(out)[3] = v->load_voltage_v;
  REAL(out)[4] = v->loss_w;
  rm_names(out, 5, "resistance_ohm", "drop_v", "drop_percent", "load_voltage_v", "loss_w");
  UNPROTECT(1);
  return out;
}

SEXP rm_out_impedance(const rm_circuits_impedance_t *v) {
  SEXP out = PROTECT(allocVector(CPLXSXP, 1));
  COMPLEX(out)[0].r = v->real;
  COMPLEX(out)[0].i = v->imag;
  UNPROTECT(1);
  return out;
}

SEXP rm_out_pair(const rm_circuits_pair_t *v) {
  SEXP out = PROTECT(allocVector(VECSXP, 4));
  SET_VECTOR_ELT(out, 0, mkString(v->kind >= 0 && v->kind < 3 ? PAIR_KINDS[v->kind] : "single"));
  SET_VECTOR_ELT(out, 1, ScalarReal(v->first));
  SET_VECTOR_ELT(out, 2, ScalarReal(v->second));
  SET_VECTOR_ELT(out, 3, ScalarReal(v->value));
  rm_names(out, 4, "kind", "first", "second", "value");
  UNPROTECT(1);
  return out;
}

SEXP rm_out_rcolors(const rm_circuits_resistor_colors_t *v) {
  SEXP out = PROTECT(allocVector(VECSXP, 3));
  SET_VECTOR_ELT(out, 0, ScalarReal(v->value));
  SET_VECTOR_ELT(out, 1, ScalarReal(v->tolerance_percent));
  SET_VECTOR_ELT(out, 2, ScalarReal(v->has_temp_coeff ? v->temp_coeff_ppm : NA_REAL));
  rm_names(out, 3, "value", "tolerance_percent", "temp_coeff_ppm");
  UNPROTECT(1);
  return out;
}

SEXP rm_out_doubles(const double *v, size_t n) {
  SEXP out = PROTECT(allocVector(REALSXP, (R_xlen_t)n));
  for (size_t i = 0; i < n; i++) REAL(out)[i] = v[i];
  UNPROTECT(1);
  return out;
}

SEXP rm_out_colors(const int32_t *v, size_t n) {
  SEXP out = PROTECT(allocVector(STRSXP, (R_xlen_t)n));
  for (size_t i = 0; i < n; i++)
    SET_STRING_ELT(out, (R_xlen_t)i, mkChar(v[i] >= 0 && v[i] < (int32_t)COUNT(COLORS) ? COLORS[v[i]] : "none"));
  UNPROTECT(1);
  return out;
}
