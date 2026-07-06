/*
 * sim_driver.c — standalone simulation driver for the arcilator-compiled
 *               buzzer_test hardware model.
 *
 * Build:
 *   arcilator --emit-llvm --observe-ports --observe-registers  \
 *             --state-file=sim_state.json                      \
 *             buzzer_test.mlir -o buzzer_test_arc.ll
 *   clang buzzer_test_arc.ll circt/sim_driver.c -o buzzer_test_sim
 *
 * Why this file is necessary
 * --------------------------
 * The LLVM IR emitted by arcilator cannot be compiled into a meaningful
 * simulation binary on its own. Three things are missing:
 *
 *   1. arcRuntimeIR_* are declared but undefined in the IR. They are hooks
 *      the compiled model calls for allocation, initialisation, and scheduling.
 *      This file provides minimal stub implementations backed by aligned_alloc,
 *      with no dependency on the CIRCT runtime library or LLVM.
 *
 *   2. The IR contains buzzer_test_main(), not main(). The linker has no entry
 *      point without a main() that calls it (or replaces it, as done here).
 *
 *   3. buzzer_test_main() reads numSteps from the zero-initialised state,
 *      runs exactly one eval call, then exits. There is no clock ticking.
 *      Meaningful simulation requires manually writing the clock input and
 *      calling the eval function for each half-cycle, which is what this
 *      file's main() does.
 *
 * State layout (from arcilator --state-file, offsets from ArcState base):
 *   offset 24 : clk input    (i1)
 *   offset 26 : clock_counter register (i15, little-endian 2 bytes)
 *   offset 31 : buzzer output (i1)  — read after rising-edge eval
 *
 * Simulation:
 *   Each "clock cycle" = two arcilator eval calls (rising then falling edge).
 *   The buzzer toggles every HALF_PERIOD=25000 cycles → 1 kHz at 50 MHz.
 *   We simulate 3 full periods (75000 cycles) and emit a VCD waveform.
 */

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ----------------------------------------------------------------------- */
/* ArcRuntime stub API                                                       */
/* The compiled model calls these. We provide minimal implementations that  */
/* do not depend on LLVM or the full CIRCT runtime library.                 */
/* ----------------------------------------------------------------------- */

#define STATE_ALLOC_BYTES 64   /* >= numStateBytes(32) + ArcState header */

typedef struct {
    uint64_t    apiVersion;
    uint64_t    numStateBytes;
    const char *modelName;
    void       *traceInfo;
} ArcRuntimeModelInfo;

uint8_t *arcRuntimeIR_allocInstance(const ArcRuntimeModelInfo *m,
                                    const char *args) {
    (void)m; (void)args;
    uint8_t *s = (uint8_t *)aligned_alloc(16, STATE_ALLOC_BYTES);
    memset(s, 0, STATE_ALLOC_BYTES);
    return s;
}

void arcRuntimeIR_deleteInstance(uint8_t *s) { free(s); }
void arcRuntimeIR_onEval(uint8_t *s)         { (void)s; }
void arcRuntimeIR_onInitialized(uint8_t *s)  { (void)s; }

/* ----------------------------------------------------------------------- */
/* Symbols provided by the arcilator-compiled LLVM IR                       */
/* ----------------------------------------------------------------------- */

extern ArcRuntimeModelInfo arcRuntimeModel_buzzer_test;
extern void buzzer_test_eval(uint8_t *state);

/* ----------------------------------------------------------------------- */
/* VCD helpers                                                               */
/* ----------------------------------------------------------------------- */

static void vcd_header(FILE *f) {
    fputs("$version arcilator standalone sim $end\n", f);
    fputs("$timescale 1ns $end\n", f);
    fputs("$scope module buzzer_test $end\n", f);
    fputs("$var wire  1 ! clk           $end\n", f);
    fputs("$var wire 15 \" clock_counter $end\n", f);
    fputs("$var wire  1 # buzzer        $end\n", f);
    fputs("$upscope $end\n", f);
    fputs("$enddefinitions $end\n", f);
}

static void vcd_time(FILE *f, long t) { fprintf(f, "#%ld\n", t); }

static void vcd_bit(FILE *f, char id, int val) {
    fprintf(f, "%d%c\n", val & 1, id);
}

static void vcd_vec15(FILE *f, char id, uint16_t val) {
    val &= 0x7FFF;
    fprintf(f, "b");
    for (int i = 14; i >= 0; i--) fprintf(f, "%d", (val >> i) & 1);
    fprintf(f, " %c\n", id);
}

/* ----------------------------------------------------------------------- */
/* Main simulation loop                                                      */
/* ----------------------------------------------------------------------- */

#define HALF_PERIOD 25000   /* buzzer period in clock cycles */
#define SIM_PERIODS 3       /* number of full buzzer periods to simulate */
#define SIM_CYCLES  (HALF_PERIOD * SIM_PERIODS)

int main(int argc, char *argv[]) {
    const char *vcd_path = (argc > 1) ? argv[1] : "buzzer_sim.vcd";

    FILE *vcd = fopen(vcd_path, "w");
    if (!vcd) { perror(vcd_path); return 1; }

    uint8_t *s = arcRuntimeIR_allocInstance(&arcRuntimeModel_buzzer_test, NULL);
    arcRuntimeIR_onInitialized(s);

    vcd_header(vcd);

    int    prev_clk    = -1;
    int    prev_buzzer = -1;
    uint16_t prev_ctr  = 0xFFFF;

    printf("Simulating %d cycles (%d buzzer periods)…\n",
           SIM_CYCLES, SIM_PERIODS);
    printf("cycle     clk  counter  buzzer\n");

    for (int cycle = 0; cycle < SIM_CYCLES; cycle++) {
        for (int edge = 0; edge < 2; edge++) {
            int clk = (edge == 0) ? 1 : 0;   /* rising then falling */
            long t  = (long)cycle * 2 + edge; /* 1 ns per half-cycle */

            s[24] = (uint8_t)clk;
            /* Reset the eval control word so buzzer_test_eval runs cleanly. */
            *(uint64_t *)(s + 16) = 0;
            buzzer_test_eval(s);

            uint16_t ctr;
            memcpy(&ctr, s + 26, 2);
            ctr &= 0x7FFF;

            int buzzer = s[31];
            int changed = (clk != prev_clk) || (ctr != prev_ctr) ||
                          (buzzer != prev_buzzer);

            if (changed) {
                vcd_time(vcd, t);
                if (clk    != prev_clk)    vcd_bit  (vcd, '!', clk);
                if (ctr    != prev_ctr)    vcd_vec15(vcd, '"', ctr);
                if (buzzer != prev_buzzer) vcd_bit  (vcd, '#', buzzer);
                prev_clk    = clk;
                prev_ctr    = ctr;
                prev_buzzer = buzzer;
            }

            /* Print on rising edge at buzzer transitions and every 10000 cycles. */
            if (edge == 0 &&
                (buzzer != ((cycle == 0) ? -1 : prev_buzzer) ||
                 cycle % 10000 == 0)) {
                printf("%6d    %d    %5d    %d\n", cycle, clk, ctr, buzzer);
            }
        }
    }

    fclose(vcd);
    arcRuntimeIR_deleteInstance(s);

    printf("\nVCD written to %s\n", vcd_path);
    printf("Open with: surfer %s\n", vcd_path);
    return 0;
}
