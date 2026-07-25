
#define _POSIX_C_SOURCE 199309L

#include <assert.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include "lab10.h"

#define SIN_LENGTH 20000000


void sin_stdlib(double* input, double* output, uint64_t length) {

    for (uint64_t i = 0; i < length; i++) {

        output[i] = sin(input[i]);

    }

}


double time_it(void (*fn)(double*, double*, uint64_t), double* in, double* out, uint64_t length) {

    struct timespec start, end;
    clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &start);
    fn(in, out, length);
    clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &end);
    return (end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) / 1e9;

}

int main(void) {

    double test_in[6]  = {0.0, 1.0, 3.14159265358979, -1.0, 0.5, 2.0};
    double out_x87[6];
    double out_std[6];

    sin_x87(test_in, out_x87, 6);
    sin_stdlib(test_in, out_std, 6);

    printf("Correctness check (x87 vs stdlib):\n");

    for (int i = 0; i < 6; i++) {

        printf("  x=%8.4f  x87=%.10f  stdlib=%.10f  diff=%.2e\n",
               test_in[i], out_x87[i], out_std[i], out_x87[i] - out_std[i]);

    }
    printf("\n");

    
    double* big_in = create_array(SIN_LENGTH);
    assert(big_in != NULL);
    double* big_out = (double*)malloc(SIN_LENGTH * sizeof(double));
    assert(big_out != NULL);

    double t;

    t = time_it(sin_x87, big_in, big_out, SIN_LENGTH);
    printf("%25s took %7.1f ms\n", "warmup", t * 1000);
    t = time_it(sin_stdlib, big_in, big_out, SIN_LENGTH);
    printf("%25s took %7.1f ms\n", "warmup", t * 1000);

    t = time_it(sin_x87, big_in, big_out, SIN_LENGTH);
    printf("%25s took %7.1f ms\n", "sin_x87", t * 1000);
    t = time_it(sin_stdlib, big_in, big_out, SIN_LENGTH);
    printf("%25s took %7.1f ms\n", "sin_stdlib", t * 1000);

    free(big_in);
    free(big_out);

    return 0;


    
}