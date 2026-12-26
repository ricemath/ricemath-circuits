/* C99 smoke test of the C interface. Run by tools/gate.sh. */
#include <math.h>
#include <stdio.h>
#include <string.h>

#include "../include/ricemath_circuits.h"

static int failures = 0;

#define CHECK(cond)                                                          \
    do {                                                                     \
        if (!(cond)) {                                                       \
            printf("FAIL line %d: %s\n", __LINE__, #cond);                   \
            failures++;                                                      \
        }                                                                    \
    } while (0)

/* Each export, called with null pointers, must answer RM_CIRCUITS_NULL. */
#define CALL_NULL(call) CHECK((call) == RM_CIRCUITS_NULL)

static void all_exports_reject_null(void) {
#include "smoke_calls.h"
}

static void plain_calls(void) {
    double out = -1.0;
    rm_circuits_detail_t d;
    double values[3] = {100.0, 200.0, 300.0};
    uint64_t ints[2] = {2, 3};
    uint64_t num = 0, den = 0;
    rm_circuits_measured_t m = {5.0, 0.01};
    rm_circuits_uncertain_t u;
    double grad[1];
    double sd[1] = {0.0};
    double v1[1] = {4700.0};
    uint16_t base[6];
    size_t needed = 0;
    int32_t colors[4];
    rm_circuits_resistor_colors_t rc;

    CHECK(rm_circuits_led_resistor(5.0, 2.0, 0.02, &out, NULL) == 0);
    CHECK(fabs(out - 150.0) < 1e-9);

    out = -1.0;
    CHECK(rm_circuits_led_resistor(1.0, 2.0, 0.02, &out, &d) == RM_CIRCUITS_INVALID);
    CHECK(out == -1.0);
    CHECK(d.kind == RM_CIRCUITS_INVALID && strcmp(d.argument, "v_supply") == 0);

    CHECK(rm_circuits_series(values, 3, &out, NULL) == 0 && out == 600.0);
    CHECK(rm_circuits_series(NULL, 3, &out, &d) == RM_CIRCUITS_NULL);
    CHECK(rm_circuits_parallel_exact(ints, 2, &num, &den, NULL) == 0 && num == 6 && den == 5);
    CHECK(rm_circuits_resistor_from_mark((const uint8_t *)"4K7", 3, &out, NULL) == 0 && out == 4700.0);
    CHECK(rm_circuits_nearest_e_series(4700.0, 2, &out, NULL) == 0 && out == 4700.0);
    CHECK(rm_circuits_nearest_e_series(4700.0, 99, &out, &d) == RM_CIRCUITS_INVALID);
    CHECK(rm_circuits_e_series_values(1, base, 3, &needed, &d) == RM_CIRCUITS_LENGTH && needed == 6);
    CHECK(rm_circuits_e_series_values(1, base, 6, &needed, NULL) == 0 && base[0] == 100 && base[5] == 680);
    CHECK(rm_circuits_adc_voltage_u(512, m, 10, &u, NULL) == 0 && fabs(u.std_dev - 0.005) < 1e-15);
    CHECK(rm_circuits_nearest_e_series_propagate(v1, sd, NULL, 2, &u, grad, NULL) == 0 && u.value == 4700.0);
    CHECK(rm_circuits_resistor_color_code(4700.0, 5.0, 4, colors, NULL) == 0);
    CHECK(colors[0] == 4 && colors[1] == 7 && colors[2] == 2 && colors[3] == 10);
    CHECK(rm_circuits_resistor_from_colors(colors, 4, &rc, NULL) == 0 && rc.value == 4700.0);
}

static void divider_example(void) {
    rm_circuits_divider_choice_t c;
    rm_circuits_detail_t d;
    double v = 0.0, p = 0.0, par = 0.0, pair[2];
    CHECK(rm_circuits_divider_from_e_series(12.0, 5.0, 12, 10000.0, 50000.0, &c, &d) == 0);
    CHECK(c.r_top == 6800.0 && c.r_bottom == 4700.0);
    CHECK(rm_circuits_voltage_divider(12.0, c.r_top, c.r_bottom, &v, NULL) == 0 && c.real_v_out == v);
    CHECK(c.current_a == 12.0 / (c.r_top + c.r_bottom));
    CHECK(rm_circuits_power_from_current(c.current_a, c.r_top, &p, NULL) == 0 && c.power_top_w == p);
    CHECK(rm_circuits_power_from_current(c.current_a, c.r_bottom, &p, NULL) == 0 && c.power_bottom_w == p);
    pair[0] = c.r_top;
    pair[1] = c.r_bottom;
    CHECK(rm_circuits_parallel(pair, 2, &par, NULL) == 0 && c.source_resistance_ohm == par);
    CHECK(fabs(c.error_percent + 1.91304347826) < 1e-9 * 1.92);
    CHECK(rm_circuits_divider_from_e_series(12.0, 12.0, 12, 10000.0, 50000.0, &c, &d) == RM_CIRCUITS_INVALID);
}

int main(void) {
    all_exports_reject_null();
    plain_calls();
    divider_example();
    if (failures != 0) {
        printf("smoke: %d failures\n", failures);
        return 1;
    }
    printf("smoke: ok\n");
    return 0;
}
