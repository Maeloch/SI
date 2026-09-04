CC ?= cc
CFLAGS ?= -std=c99 -Wall -Wextra -O2 -Iinclude
LDLIBS := -lm

SRC := src/si_value.c src/si_units.c src/si_constants.c src/si_rounding.c src/si_temperature.c
OBJ := $(SRC:.c=.o)

.PHONY: all test clean

all: libsi.a

libsi.a: $(OBJ)
	ar rcs $@ $(OBJ)

test: tests/test_si.c libsi.a
	$(CC) $(CFLAGS) -o tests/test_si tests/test_si.c libsi.a $(LDLIBS)
	./tests/test_si

clean:
	rm -f $(OBJ) libsi.a tests/test_si
