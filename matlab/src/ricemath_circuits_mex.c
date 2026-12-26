/* ricemath_circuits_mex.c: MEX gateway of the MATLAB and Octave package over capi/.
 * Written by tools/gen_matlab.py. Do not edit by hand.
 * Call: ricemath_circuits_mex("name", arg1, arg2, ...). Arrays work element by element. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "mex.h"
#include "ricemath_circuits.h"

static const char *const KINDS[] = {"ok", "invalid", "length", "overflow", "null", "internal"};

static void fail(int32_t status, const rm_circuits_detail_t *d) {
    char id[64];
    int k = (status >= 1 && status <= 5) ? (int)status : 5;
    (void)sprintf(id, "ricemath:circuits:%s", KINDS[k]);
    mexErrMsgIdAndTxt(id, "%s: %s", d->argument, d->reason);
}

static void bad(const char *fn, const char *arg, const char *why) {
    mexErrMsgIdAndTxt("ricemath:circuits:invalid", "%s: %s: %s", fn, arg, why);
}

/* Reads a whole number argument from a double. */
static double whole(const char *fn, const char *arg, double x, double lo, double hi) {
    if (!(x == floor(x)) || x < lo || x > hi) {
        bad(fn, arg, "must be a whole number in range");
    }
    return x;
}

static int32_t series_index(const char *fn, double x) {
    static const double S[] = {3, 6, 12, 24, 48, 96, 192};
    int i;
    for (i = 0; i < 7; i++) {
        if (x == S[i]) {
            return (int32_t)i;
        }
    }
    bad(fn, "series", "must be 3, 6, 12, 24, 48, 96 or 192");
    return 0;
}

/* Checks the inputs and finds the shape of the result: all inputs have one size or are scalars. */
static const mxArray *shape(const char *fn, const char *const *names, int count, int nrhs, const mxArray **in,
                            size_t *n) {
    const mxArray *src = in[0];
    int i;
    *n = 1;
    if (nrhs != count) {
        mexErrMsgIdAndTxt("ricemath:circuits:arguments", "%s: expected %d inputs", fn, count);
    }
    for (i = 0; i < count; i++) {
        size_t m;
        if (!mxIsChar(in[i]) && (!mxIsDouble(in[i]) || mxIsComplex(in[i]))) {
            bad(fn, names[i], "must be a real double array");
        }
        m = mxGetNumberOfElements(in[i]);
        if (m != 1) {
            if (*n != 1 && m != *n) {
                bad(fn, names[i], "must have the same size as the other array inputs");
            }
            *n = m;
            src = in[i];
        }
    }
    return src;
}

static mxArray *make(const mxArray *src, size_t n) {
    return n == 1 ? mxCreateDoubleScalar(0.0)
                  : mxCreateNumericArray(mxGetNumberOfDimensions(src), mxGetDimensions(src), mxDOUBLE_CLASS, mxREAL);
}

static void f_adc_code(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_in", "v_ref", "bits"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    uint32_t o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("adc_code", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_adc_code(x0, x1, (uint32_t)whole("adc_code", "bits", x2, 0, 4294967295.0), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_adc_voltage(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"code", "v_ref", "bits"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("adc_voltage", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_adc_voltage((uint32_t)whole("adc_voltage", "code", x0, 0, 4294967295.0), x1, (uint32_t)whole("adc_voltage", "bits", x2, 0, 4294967295.0), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_amplitude_ratio_from_db(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"db"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("amplitude_ratio_from_db", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_amplitude_ratio_from_db(x0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_awg_area_mm2(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"gauge"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("awg_area_mm2", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_awg_area_mm2((int32_t)whole("awg_area_mm2", "gauge", x0, -1e9, 1e9), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_awg_diameter_mm(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"gauge"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("awg_diameter_mm", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_awg_diameter_mm((int32_t)whole("awg_diameter_mm", "gauge", x0, -1e9, 1e9), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_awg_from_diameter_mm(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"diameter_mm"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("awg_from_diameter_mm", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_awg_from_diameter_mm(x0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_bandwidth_hz(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"center_hz", "q"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("bandwidth_hz", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_bandwidth_hz(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_battery_life_h(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"capacity_ah", "current_a"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("battery_life_h", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_battery_life_h(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_capacitor_energy_j(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"capacitance_f", "voltage"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("capacitor_energy_j", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_capacitor_energy_j(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_capacitor_from_mark(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"text"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    char *t0;
    n = 1; src = in[0];
    (void)shape("capacitor_from_mark", names, 1, nrhs, in, &n); n = 1;
    if (!mxIsChar(in[0])) { bad("capacitor_from_mark", "text", "must be text"); }
    t0 = mxArrayToString(in[0]);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        memset(&d, 0, sizeof d);
        st = rm_circuits_capacitor_from_mark((const uint8_t *)t0, strlen(t0), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_capacitors_parallel(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"values"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    size_t len0; const double *v0;
    n = 1; src = in[0];
    (void)shape("capacitors_parallel", names, 1, nrhs, in, &n); n = 1;
    len0 = mxGetNumberOfElements(in[0]);
    v0 = (const double *)mxGetPr(in[0]);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        memset(&d, 0, sizeof d);
        st = rm_circuits_capacitors_parallel(v0, len0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_capacitors_series(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"values"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    size_t len0; const double *v0;
    n = 1; src = in[0];
    (void)shape("capacitors_series", names, 1, nrhs, in, &n); n = 1;
    len0 = mxGetNumberOfElements(in[0]);
    v0 = (const double *)mxGetPr(in[0]);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        memset(&d, 0, sizeof d);
        st = rm_circuits_capacitors_series(v0, len0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_current_divider(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"i_in", "r_branch", "r_other"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("current_divider", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_current_divider(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_db_from_amplitude_ratio(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"ratio"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("db_from_amplitude_ratio", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_db_from_amplitude_ratio(x0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_db_from_power_ratio(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"ratio"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("db_from_power_ratio", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_db_from_power_ratio(x0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_dbm_from_watt(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"watt"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("dbm_from_watt", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_dbm_from_watt(x0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_delta_to_wye(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r_ab", "r_bc", "r_ca"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0[3];
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    double x0, x1, x2;
    src = shape("delta_to_wye", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_delta_to_wye(x0, x1, x2, o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0[0];
        p1[k] = (double)o0[1];
        p2[k] = (double)o0[2];
    }
    { static const char *f[] = {"r_a", "r_b", "r_c"}; mxArray *s = mxCreateStructMatrix(1, 1, 3, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      res[0] = s; }
}

static void f_divider_best_pair(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"ratio", "series", "total_min", "total_max"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    double o1;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    double x0, x1, x2, x3;
    src = shape("divider_best_pair", names, 4, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_divider_best_pair(x0, series_index("divider_best_pair", x1), x2, x3, &o0, &o1, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
        p1[k] = (double)o1;
    }
    { static const char *f[] = {"top", "bottom"}; mxArray *s = mxCreateStructMatrix(1, 1, 2, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      res[0] = s; }
}

static void f_divider_from_e_series(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_in", "v_out", "series", "total_min", "total_max"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    rm_circuits_divider_choice_t o0;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    mxArray *a3; double *p3;
    mxArray *a4; double *p4;
    mxArray *a5; double *p5;
    mxArray *a6; double *p6;
    mxArray *a7; double *p7;
    double x0, x1, x2, x3, x4;
    src = shape("divider_from_e_series", names, 5, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    a3 = make(src, n); p3 = mxGetPr(a3);
    a4 = make(src, n); p4 = mxGetPr(a4);
    a5 = make(src, n); p5 = mxGetPr(a5);
    a6 = make(src, n); p6 = mxGetPr(a6);
    a7 = make(src, n); p7 = mxGetPr(a7);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        x4 = mxGetPr(in[4])[mxGetNumberOfElements(in[4]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_divider_from_e_series(x0, x1, series_index("divider_from_e_series", x2), x3, x4, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0.r_top;
        p1[k] = (double)o0.r_bottom;
        p2[k] = (double)o0.real_v_out;
        p3[k] = (double)o0.error_percent;
        p4[k] = (double)o0.current_a;
        p5[k] = (double)o0.power_top_w;
        p6[k] = (double)o0.power_bottom_w;
        p7[k] = (double)o0.source_resistance_ohm;
    }
    { static const char *f[] = {"r_top", "r_bottom", "real_v_out", "error_percent", "current_a", "power_top_w", "power_bottom_w", "source_resistance_ohm"}; mxArray *s = mxCreateStructMatrix(1, 1, 8, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      mxSetField(s, 0, f[3], a3);
      mxSetField(s, 0, f[4], a4);
      mxSetField(s, 0, f[5], a5);
      mxSetField(s, 0, f[6], a6);
      mxSetField(s, 0, f[7], a7);
      res[0] = s; }
}

static void f_e_series_above(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"value", "series"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("e_series_above", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_e_series_above(x0, series_index("e_series_above", x1), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_e_series_below(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"value", "series"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("e_series_below", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_e_series_below(x0, series_index("e_series_below", x1), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_e_series_values(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"series"};
    size_t n, needed = 0, k; uint16_t o[256]; rm_circuits_detail_t d; mxArray *r; double *p;
    (void)shape("e_series_values", names, 1, nrhs, in, &n);
    memset(&d, 0, sizeof d);
    {
        int32_t st = rm_circuits_e_series_values(series_index("e_series_values", mxGetScalar(in[0])), o, 256, &needed, &d);
        if (st) { fail(st, &d); }
    }
    r = mxCreateDoubleMatrix(1, (mwSize)needed, mxREAL); p = mxGetPr(r);
    for (k = 0; k < needed; k++) { p[k] = (double)o[k]; }
    res[0] = r;
}

static void f_identity(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"value"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("identity", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_identity(x0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_impedance_rlc_parallel(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "r", "inductance_h", "capacitance_f"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    rm_circuits_impedance_t o0;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    mxArray *a3; double *p3;
    double x0, x1, x2, x3;
    src = shape("impedance_rlc_parallel", names, 4, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    a3 = make(src, n); p3 = mxGetPr(a3);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_impedance_rlc_parallel(x0, x1, x2, x3, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0.real;
        p1[k] = (double)o0.imag;
        p2[k] = (double)o0.magnitude;
        p3[k] = (double)o0.phase_rad;
    }
    { static const char *f[] = {"real", "imag", "magnitude", "phase_rad"}; mxArray *s = mxCreateStructMatrix(1, 1, 4, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      mxSetField(s, 0, f[3], a3);
      res[0] = s; }
}

static void f_impedance_rlc_series(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "r", "inductance_h", "capacitance_f"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    rm_circuits_impedance_t o0;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    mxArray *a3; double *p3;
    double x0, x1, x2, x3;
    src = shape("impedance_rlc_series", names, 4, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    a3 = make(src, n); p3 = mxGetPr(a3);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_impedance_rlc_series(x0, x1, x2, x3, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0.real;
        p1[k] = (double)o0.imag;
        p2[k] = (double)o0.magnitude;
        p3[k] = (double)o0.phase_rad;
    }
    { static const char *f[] = {"real", "imag", "magnitude", "phase_rad"}; mxArray *s = mxCreateStructMatrix(1, 1, 4, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      mxSetField(s, 0, f[3], a3);
      res[0] = s; }
}

static void f_inductor_energy_j(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"inductance_h", "current"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("inductor_energy_j", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_inductor_energy_j(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_is_e_series(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"value", "series"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    int32_t o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("is_e_series", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_is_e_series(x0, series_index("is_e_series", x1), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_lc_resonance_hz(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"inductance_h", "capacitance_f"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("lc_resonance_hz", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_lc_resonance_hz(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_led_resistor(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_supply", "v_forward", "current_a"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("led_resistor", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_led_resistor(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_led_resistor_from_e_series(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_supply", "v_forward", "current_a", "leds_in_series", "series"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    rm_circuits_led_resistor_choice_t o0;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    mxArray *a3; double *p3;
    mxArray *a4; double *p4;
    mxArray *a5; double *p5;
    mxArray *a6; double *p6;
    double x0, x1, x2, x3, x4;
    src = shape("led_resistor_from_e_series", names, 5, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    a3 = make(src, n); p3 = mxGetPr(a3);
    a4 = make(src, n); p4 = mxGetPr(a4);
    a5 = make(src, n); p5 = mxGetPr(a5);
    a6 = make(src, n); p6 = mxGetPr(a6);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        x4 = mxGetPr(in[4])[mxGetNumberOfElements(in[4]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_led_resistor_from_e_series(x0, x1, x2, (uint32_t)whole("led_resistor_from_e_series", "leds_in_series", x3, 0, 4294967295.0), series_index("led_resistor_from_e_series", x4), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0.exact_ohm;
        p1[k] = (double)o0.resistor_ohm;
        p2[k] = (double)o0.real_current_a;
        p3[k] = (double)o0.resistor_power_w;
        p4[k] = (double)o0.led_power_w;
        p5[k] = (double)o0.supply_power_w;
        p6[k] = (double)o0.efficiency;
    }
    { static const char *f[] = {"exact_ohm", "resistor_ohm", "real_current_a", "resistor_power_w", "led_power_w", "supply_power_w", "efficiency"}; mxArray *s = mxCreateStructMatrix(1, 1, 7, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      mxSetField(s, 0, f[3], a3);
      mxSetField(s, 0, f[4], a4);
      mxSetField(s, 0, f[5], a5);
      mxSetField(s, 0, f[6], a6);
      res[0] = s; }
}

static void f_led_resistor_power_w(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_supply", "v_forward", "current_a"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("led_resistor_power_w", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_led_resistor_power_w(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_nearest_e_series(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"value", "series"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("nearest_e_series", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_nearest_e_series(x0, series_index("nearest_e_series", x1), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_ohms_law_current(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"voltage", "resistance"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("ohms_law_current", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_ohms_law_current(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_ohms_law_resistance(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"voltage", "current"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("ohms_law_resistance", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_ohms_law_resistance(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_ohms_law_voltage(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"current", "resistance"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("ohms_law_voltage", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_ohms_law_voltage(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_opamp_bandwidth_hz(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"gain_bandwidth_hz", "noise_gain"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("opamp_bandwidth_hz", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_opamp_bandwidth_hz(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_opamp_gain_inverting(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r_f", "r_in"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("opamp_gain_inverting", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_opamp_gain_inverting(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_opamp_gain_noninverting(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r_f", "r_g"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("opamp_gain_noninverting", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_opamp_gain_noninverting(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_opamp_output_difference(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"gain", "v_plus", "v_minus"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("opamp_output_difference", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_opamp_output_difference(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_parallel(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"values"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    size_t len0; const double *v0;
    n = 1; src = in[0];
    (void)shape("parallel", names, 1, nrhs, in, &n); n = 1;
    len0 = mxGetNumberOfElements(in[0]);
    v0 = (const double *)mxGetPr(in[0]);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        memset(&d, 0, sizeof d);
        st = rm_circuits_parallel(v0, len0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_parallel_exact(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"values"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    uint64_t o0;
    uint64_t o1;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    size_t len0; const double *v0;
    uint64_t *w0;
    n = 1; src = in[0];
    (void)shape("parallel_exact", names, 1, nrhs, in, &n); n = 1;
    len0 = mxGetNumberOfElements(in[0]);
    v0 = (const double *)mxGetPr(in[0]);
    w0 = (uint64_t *)mxMalloc((len0 + 1) * sizeof(uint64_t));
    for (k = 0; k < len0; k++) { w0[k] = (uint64_t)whole("parallel_exact", "values", v0[k], 0, 1e18); }
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    for (k = 0; k < n; k++) {
        memset(&d, 0, sizeof d);
        st = rm_circuits_parallel_exact(w0, len0, &o0, &o1, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
        p1[k] = (double)o1;
    }
    { static const char *f[] = {"numerator", "denominator"}; mxArray *s = mxCreateStructMatrix(1, 1, 2, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      res[0] = s; }
}

static void f_power_from_current(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"current", "resistance"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("power_from_current", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_power_from_current(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_power_from_voltage(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"voltage", "resistance"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("power_from_voltage", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_power_from_voltage(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_power_ratio_from_db(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"db"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("power_ratio_from_db", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_power_ratio_from_db(x0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_quality_factor_parallel(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r", "inductance_h", "capacitance_f"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("quality_factor_parallel", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_quality_factor_parallel(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_quality_factor_series(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r", "inductance_h", "capacitance_f"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("quality_factor_series", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_quality_factor_series(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rc_charge_voltage(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_in", "r", "c", "time_s"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2, x3;
    src = shape("rc_charge_voltage", names, 4, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_charge_voltage(x0, x1, x2, x3, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rc_cutoff_hz(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r", "c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("rc_cutoff_hz", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_cutoff_hz(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rc_discharge_voltage(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_start", "r", "c", "time_s"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2, x3;
    src = shape("rc_discharge_voltage", names, 4, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_discharge_voltage(x0, x1, x2, x3, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rc_highpass_gain(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "r", "c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("rc_highpass_gain", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_highpass_gain(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rc_highpass_phase_rad(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "r", "c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("rc_highpass_phase_rad", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_highpass_phase_rad(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rc_lowpass_gain(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "r", "c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("rc_lowpass_gain", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_lowpass_gain(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rc_lowpass_phase_rad(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "r", "c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("rc_lowpass_phase_rad", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_lowpass_phase_rad(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rc_pair_for_cutoff(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "series", "c_min_f", "c_max_f"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    double o1;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    double x0, x1, x2, x3;
    src = shape("rc_pair_for_cutoff", names, 4, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_pair_for_cutoff(x0, series_index("rc_pair_for_cutoff", x1), x2, x3, &o0, &o1, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
        p1[k] = (double)o1;
    }
    { static const char *f[] = {"r", "c"}; mxArray *s = mxCreateStructMatrix(1, 1, 2, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      res[0] = s; }
}

static void f_rc_time_constant(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r", "c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("rc_time_constant", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_time_constant(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rc_time_to_voltage(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_in", "r", "c", "v_target"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2, x3;
    src = shape("rc_time_to_voltage", names, 4, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rc_time_to_voltage(x0, x1, x2, x3, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_reactance_capacitor(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "capacitance_f"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("reactance_capacitor", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_reactance_capacitor(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_reactance_inductor(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "inductance_h"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("reactance_inductor", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_reactance_inductor(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_resistor_best_pair(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"value", "series"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    rm_circuits_pair_t o0;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    mxArray *a3; double *p3;
    double x0, x1;
    src = shape("resistor_best_pair", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    a3 = make(src, n); p3 = mxGetPr(a3);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_resistor_best_pair(x0, series_index("resistor_best_pair", x1), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0.kind;
        p1[k] = (double)o0.first;
        p2[k] = (double)o0.second;
        p3[k] = (double)o0.value;
    }
    { static const char *f[] = {"kind", "first", "second", "value"}; mxArray *s = mxCreateStructMatrix(1, 1, 4, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      mxSetField(s, 0, f[3], a3);
      res[0] = s; }
}

static void f_resistor_color_code(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"value", "tolerance_percent", "bands"};
    size_t n; int32_t o[8]; rm_circuits_detail_t d; size_t b, k; mxArray *r; double *p;
    (void)shape("resistor_color_code", names, 3, nrhs, in, &n);
    b = (size_t)whole("resistor_color_code", "bands", mxGetScalar(in[2]), 0, 5);
    memset(&d, 0, sizeof d);
    {
        int32_t st = rm_circuits_resistor_color_code(mxGetScalar(in[0]), mxGetScalar(in[1]), b, o, &d);
        if (st) { fail(st, &d); }
    }
    r = mxCreateDoubleMatrix(1, (mwSize)b, mxREAL); p = mxGetPr(r);
    for (k = 0; k < b; k++) { p[k] = (double)o[k]; }
    res[0] = r;
}

static void f_resistor_from_colors(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"bands"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    rm_circuits_resistor_colors_t o0;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    mxArray *a3; double *p3;
    size_t len0; const double *v0;
    int32_t *w0;
    n = 1; src = in[0];
    (void)shape("resistor_from_colors", names, 1, nrhs, in, &n); n = 1;
    len0 = mxGetNumberOfElements(in[0]);
    v0 = (const double *)mxGetPr(in[0]);
    w0 = (int32_t *)mxMalloc((len0 + 1) * sizeof(int32_t));
    for (k = 0; k < len0; k++) { w0[k] = (int32_t)whole("resistor_from_colors", "bands", v0[k], 0, 1e18); }
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    a3 = make(src, n); p3 = mxGetPr(a3);
    for (k = 0; k < n; k++) {
        memset(&d, 0, sizeof d);
        st = rm_circuits_resistor_from_colors(w0, len0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0.value;
        p1[k] = (double)o0.tolerance_percent;
        p2[k] = (double)o0.has_temp_coeff;
        p3[k] = (double)o0.temp_coeff_ppm;
    }
    { static const char *f[] = {"value", "tolerance_percent", "has_temp_coeff", "temp_coeff_ppm"}; mxArray *s = mxCreateStructMatrix(1, 1, 4, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      mxSetField(s, 0, f[3], a3);
      res[0] = s; }
}

static void f_resistor_from_mark(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"text"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    char *t0;
    n = 1; src = in[0];
    (void)shape("resistor_from_mark", names, 1, nrhs, in, &n); n = 1;
    if (!mxIsChar(in[0])) { bad("resistor_from_mark", "text", "must be text"); }
    t0 = mxArrayToString(in[0]);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        memset(&d, 0, sizeof d);
        st = rm_circuits_resistor_from_mark((const uint8_t *)t0, strlen(t0), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rl_cutoff_hz(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r", "inductance_h"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("rl_cutoff_hz", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rl_cutoff_hz(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_rl_time_constant(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"inductance_h", "r"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("rl_time_constant", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_rl_time_constant(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_series(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"values"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    size_t len0; const double *v0;
    n = 1; src = in[0];
    (void)shape("series", names, 1, nrhs, in, &n); n = 1;
    len0 = mxGetNumberOfElements(in[0]);
    v0 = (const double *)mxGetPr(in[0]);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        memset(&d, 0, sizeof d);
        st = rm_circuits_series(v0, len0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_series_tolerance_percent(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"series"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("series_tolerance_percent", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_series_tolerance_percent(series_index("series_tolerance_percent", x0), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_timer_555_astable(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"ra", "rb", "c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    rm_circuits_astable555_t o0;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    mxArray *a3; double *p3;
    mxArray *a4; double *p4;
    double x0, x1, x2;
    src = shape("timer_555_astable", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    a3 = make(src, n); p3 = mxGetPr(a3);
    a4 = make(src, n); p4 = mxGetPr(a4);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_timer_555_astable(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0.time_high_s;
        p1[k] = (double)o0.time_low_s;
        p2[k] = (double)o0.period_s;
        p3[k] = (double)o0.frequency_hz;
        p4[k] = (double)o0.duty;
    }
    { static const char *f[] = {"time_high_s", "time_low_s", "period_s", "frequency_hz", "duty"}; mxArray *s = mxCreateStructMatrix(1, 1, 5, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      mxSetField(s, 0, f[3], a3);
      mxSetField(s, 0, f[4], a4);
      res[0] = s; }
}

static void f_timer_555_monostable(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r", "c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1;
    src = shape("timer_555_monostable", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_timer_555_monostable(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_timer_555_parts(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"frequency_hz", "duty", "series", "c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    double o1;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    double x0, x1, x2, x3;
    src = shape("timer_555_parts", names, 4, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_timer_555_parts(x0, x1, series_index("timer_555_parts", x2), x3, &o0, &o1, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
        p1[k] = (double)o1;
    }
    { static const char *f[] = {"ra", "rb"}; mxArray *s = mxCreateStructMatrix(1, 1, 2, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      res[0] = s; }
}

static void f_tolerance(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"value", "percent"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    rm_circuits_measured_t o0;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    double x0, x1;
    src = shape("tolerance", names, 2, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_tolerance(x0, x1, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0.value;
        p1[k] = (double)o0.std_dev;
    }
    { static const char *f[] = {"value", "std_dev"}; mxArray *s = mxCreateStructMatrix(1, 1, 2, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      res[0] = s; }
}

static void f_voltage_divider(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_in", "r_top", "r_bottom"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("voltage_divider", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_voltage_divider(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_voltage_divider_loaded(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_in", "r_top", "r_bottom", "r_load"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2, x3;
    src = shape("voltage_divider_loaded", names, 4, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_voltage_divider_loaded(x0, x1, x2, x3, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_watt_from_dbm(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"dbm"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0;
    src = shape("watt_from_dbm", names, 1, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_watt_from_dbm(x0, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_wheatstone_unknown(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r1", "r2", "r3"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("wheatstone_unknown", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_wheatstone_unknown(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_wheatstone_voltage(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"v_in", "r1", "r2", "r3", "r4"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2, x3, x4;
    src = shape("wheatstone_voltage", names, 5, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        x4 = mxGetPr(in[4])[mxGetNumberOfElements(in[4]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_wheatstone_voltage(x0, x1, x2, x3, x4, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_wire_resistance(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"length_m", "area_m2", "resistivity_ohm_m"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0;
    mxArray *a0; double *p0;
    double x0, x1, x2;
    src = shape("wire_resistance", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_wire_resistance(x0, x1, x2, &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0;
    }
    res[0] = a0;
}

static void f_wire_voltage_drop(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"current_a", "length_m", "area_mm2", "resistivity_ohm_m", "v_supply", "circuit"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    rm_circuits_wire_voltage_drop_t o0;
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    mxArray *a3; double *p3;
    mxArray *a4; double *p4;
    double x0, x1, x2, x3, x4, x5;
    src = shape("wire_voltage_drop", names, 6, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    a3 = make(src, n); p3 = mxGetPr(a3);
    a4 = make(src, n); p4 = mxGetPr(a4);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        x3 = mxGetPr(in[3])[mxGetNumberOfElements(in[3]) == 1 ? 0 : k];
        x4 = mxGetPr(in[4])[mxGetNumberOfElements(in[4]) == 1 ? 0 : k];
        x5 = mxGetPr(in[5])[mxGetNumberOfElements(in[5]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_wire_voltage_drop(x0, x1, x2, x3, x4, (int32_t)whole("wire_voltage_drop", "circuit", x5, -1e9, 1e9), &o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0.resistance_ohm;
        p1[k] = (double)o0.drop_v;
        p2[k] = (double)o0.drop_percent;
        p3[k] = (double)o0.load_voltage_v;
        p4[k] = (double)o0.loss_w;
    }
    { static const char *f[] = {"resistance_ohm", "drop_v", "drop_percent", "load_voltage_v", "loss_w"}; mxArray *s = mxCreateStructMatrix(1, 1, 5, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      mxSetField(s, 0, f[3], a3);
      mxSetField(s, 0, f[4], a4);
      res[0] = s; }
}

static void f_wye_to_delta(int nrhs, const mxArray **in, mxArray **res) {
    static const char *const names[] = {"r_a", "r_b", "r_c"};
    size_t n, k;
    const mxArray *src;
    rm_circuits_detail_t d;
    int32_t st;
    double o0[3];
    mxArray *a0; double *p0;
    mxArray *a1; double *p1;
    mxArray *a2; double *p2;
    double x0, x1, x2;
    src = shape("wye_to_delta", names, 3, nrhs, in, &n);
    a0 = make(src, n); p0 = mxGetPr(a0);
    a1 = make(src, n); p1 = mxGetPr(a1);
    a2 = make(src, n); p2 = mxGetPr(a2);
    for (k = 0; k < n; k++) {
        x0 = mxGetPr(in[0])[mxGetNumberOfElements(in[0]) == 1 ? 0 : k];
        x1 = mxGetPr(in[1])[mxGetNumberOfElements(in[1]) == 1 ? 0 : k];
        x2 = mxGetPr(in[2])[mxGetNumberOfElements(in[2]) == 1 ? 0 : k];
        memset(&d, 0, sizeof d);
        st = rm_circuits_wye_to_delta(x0, x1, x2, o0, &d);
        if (st) { fail(st, &d); }
        p0[k] = (double)o0[0];
        p1[k] = (double)o0[1];
        p2[k] = (double)o0[2];
    }
    { static const char *f[] = {"r_ab", "r_bc", "r_ca"}; mxArray *s = mxCreateStructMatrix(1, 1, 3, f);
      mxSetField(s, 0, f[0], a0);
      mxSetField(s, 0, f[1], a1);
      mxSetField(s, 0, f[2], a2);
      res[0] = s; }
}

typedef void (*handler)(int, const mxArray **, mxArray **);
static const struct { const char *name; handler fn; } TABLE[] = {
    {"adc_code", f_adc_code},
    {"adc_voltage", f_adc_voltage},
    {"amplitude_ratio_from_db", f_amplitude_ratio_from_db},
    {"awg_area_mm2", f_awg_area_mm2},
    {"awg_diameter_mm", f_awg_diameter_mm},
    {"awg_from_diameter_mm", f_awg_from_diameter_mm},
    {"bandwidth_hz", f_bandwidth_hz},
    {"battery_life_h", f_battery_life_h},
    {"capacitor_energy_j", f_capacitor_energy_j},
    {"capacitor_from_mark", f_capacitor_from_mark},
    {"capacitors_parallel", f_capacitors_parallel},
    {"capacitors_series", f_capacitors_series},
    {"current_divider", f_current_divider},
    {"db_from_amplitude_ratio", f_db_from_amplitude_ratio},
    {"db_from_power_ratio", f_db_from_power_ratio},
    {"dbm_from_watt", f_dbm_from_watt},
    {"delta_to_wye", f_delta_to_wye},
    {"divider_best_pair", f_divider_best_pair},
    {"divider_from_e_series", f_divider_from_e_series},
    {"e_series_above", f_e_series_above},
    {"e_series_below", f_e_series_below},
    {"e_series_values", f_e_series_values},
    {"identity", f_identity},
    {"impedance_rlc_parallel", f_impedance_rlc_parallel},
    {"impedance_rlc_series", f_impedance_rlc_series},
    {"inductor_energy_j", f_inductor_energy_j},
    {"is_e_series", f_is_e_series},
    {"lc_resonance_hz", f_lc_resonance_hz},
    {"led_resistor", f_led_resistor},
    {"led_resistor_from_e_series", f_led_resistor_from_e_series},
    {"led_resistor_power_w", f_led_resistor_power_w},
    {"nearest_e_series", f_nearest_e_series},
    {"ohms_law_current", f_ohms_law_current},
    {"ohms_law_resistance", f_ohms_law_resistance},
    {"ohms_law_voltage", f_ohms_law_voltage},
    {"opamp_bandwidth_hz", f_opamp_bandwidth_hz},
    {"opamp_gain_inverting", f_opamp_gain_inverting},
    {"opamp_gain_noninverting", f_opamp_gain_noninverting},
    {"opamp_output_difference", f_opamp_output_difference},
    {"parallel", f_parallel},
    {"parallel_exact", f_parallel_exact},
    {"power_from_current", f_power_from_current},
    {"power_from_voltage", f_power_from_voltage},
    {"power_ratio_from_db", f_power_ratio_from_db},
    {"quality_factor_parallel", f_quality_factor_parallel},
    {"quality_factor_series", f_quality_factor_series},
    {"rc_charge_voltage", f_rc_charge_voltage},
    {"rc_cutoff_hz", f_rc_cutoff_hz},
    {"rc_discharge_voltage", f_rc_discharge_voltage},
    {"rc_highpass_gain", f_rc_highpass_gain},
    {"rc_highpass_phase_rad", f_rc_highpass_phase_rad},
    {"rc_lowpass_gain", f_rc_lowpass_gain},
    {"rc_lowpass_phase_rad", f_rc_lowpass_phase_rad},
    {"rc_pair_for_cutoff", f_rc_pair_for_cutoff},
    {"rc_time_constant", f_rc_time_constant},
    {"rc_time_to_voltage", f_rc_time_to_voltage},
    {"reactance_capacitor", f_reactance_capacitor},
    {"reactance_inductor", f_reactance_inductor},
    {"resistor_best_pair", f_resistor_best_pair},
    {"resistor_color_code", f_resistor_color_code},
    {"resistor_from_colors", f_resistor_from_colors},
    {"resistor_from_mark", f_resistor_from_mark},
    {"rl_cutoff_hz", f_rl_cutoff_hz},
    {"rl_time_constant", f_rl_time_constant},
    {"series", f_series},
    {"series_tolerance_percent", f_series_tolerance_percent},
    {"timer_555_astable", f_timer_555_astable},
    {"timer_555_monostable", f_timer_555_monostable},
    {"timer_555_parts", f_timer_555_parts},
    {"tolerance", f_tolerance},
    {"voltage_divider", f_voltage_divider},
    {"voltage_divider_loaded", f_voltage_divider_loaded},
    {"watt_from_dbm", f_watt_from_dbm},
    {"wheatstone_unknown", f_wheatstone_unknown},
    {"wheatstone_voltage", f_wheatstone_voltage},
    {"wire_resistance", f_wire_resistance},
    {"wire_voltage_drop", f_wire_voltage_drop},
    {"wye_to_delta", f_wye_to_delta},
};

void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[]) {
    char *name;
    size_t i;
    (void)nlhs;
    if (nrhs < 1 || !mxIsChar(prhs[0])) {
        mexErrMsgIdAndTxt("ricemath:circuits:arguments", "the first input must be the function name");
    }
    name = mxArrayToString(prhs[0]);
    for (i = 0; i < sizeof TABLE / sizeof TABLE[0]; i++) {
        if (strcmp(TABLE[i].name, name) == 0) {
            TABLE[i].fn(nrhs - 1, prhs + 1, plhs);
            return;
        }
    }
    mexErrMsgIdAndTxt("ricemath:circuits:arguments", "unknown function %s", name);
}
