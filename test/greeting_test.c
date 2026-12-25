#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "greeting.h"

int main(void) {
    const char *got = greeting();
    const char *want = "Hello, world!";
    if (strcmp(got, want) != 0) {
        fprintf(stderr, "greeting() = \"%s\", want \"%s\"\n", got, want);
        return EXIT_FAILURE;
    }
    return EXIT_SUCCESS;
}
