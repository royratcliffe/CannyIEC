#include <stdio.h>

#include "iec_std_lib.h"
#include "accessor.h"
#include "POUS.h"
#include "POUS.c"

TIME __CURRENT_TIME;

int main(void)
{
    TESTS_data__ tests;
    TESTS_init__(&tests, 0);
    TESTS_body__(&tests);
    if (__GET_VAR(tests.FAILURES) != 0) {
        fprintf(stderr, "Structured Text tests failed: %d\n",
                __GET_VAR(tests.FAILURES));
        return 1;
    }
    puts("Structured Text tests passed");
    return 0;
}
