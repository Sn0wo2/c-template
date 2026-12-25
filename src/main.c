#include <stdio.h>
#include <stdlib.h>

#include "greeting.h"

int main(void) { return puts(greeting()) == EOF ? EXIT_FAILURE : EXIT_SUCCESS; }
