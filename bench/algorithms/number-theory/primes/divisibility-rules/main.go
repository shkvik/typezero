package main

import (
	"algorithms/shared"
	"fmt"
)

// digitsFor says how many last digits tell if a number is divisible; 0 if any count is not enough.
func digitsFor(base, part int) int {
	rest := 1

	for count := 1; count <= 10; count++ {
		rest = rest * base % part

		if rest == 0 {
			return count
		}
	}

	return 0
}

func typeOf(base, part int) string {
	switch {
	case digitsFor(base, part) > 0:
		return "2-type"
	case (base-1)%part == 0:
		return "3-type"
	case (base+1)%part == 0:
		return "11-type"
	}

	return "7-type"
}

func isMixed(base, divisor int) bool {
	rest := divisor

	for factor := 2; factor <= divisor; factor++ {
		part := 1

		for rest%factor == 0 {
			rest /= factor
			part *= factor
		}
		if part > 1 && typeOf(base, part) == "7-type" {
			return false
		}
	}

	return true
}

func main() {
	base, divisor := shared.ReadPair()
	kind := typeOf(base, divisor)

	if kind == "7-type" && isMixed(base, divisor) {
		kind = "6-type"
	}

	fmt.Println(kind)

	if kind == "2-type" {
		fmt.Println(digitsFor(base, divisor))
	}
}
