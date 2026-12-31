package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
	"strconv"
	"strings"
)

// field has polynomials over two values, each bit is a coefficient, taken modulo one of them.
type field struct {
	polynomial, degree int
}

func (f field) shifted(value int) int {
	value <<= 1

	if value>>f.degree&1 == 1 {
		value ^= f.polynomial
	}

	return value
}

func (f field) multiply(first, second int) int {
	result := 0

	for bit := f.degree; bit >= 0; bit-- {
		result = f.shifted(result) ^ first*(second>>bit&1)
	}

	return result
}

// orderOf gives the first power of x that is 1: small steps are kept, then giant ones look for them.
func orderOf(polynomial int) int {
	const steps = 1 << 18

	if polynomial == 1 {
		return 1
	}

	own := field{polynomial, bits.Len(uint(polynomial)) - 1}
	small := make(map[int]int, steps)
	value := 1

	for step := range steps {
		small[value] = step
		value = own.shifted(value)
	}

	giant := value

	for step := 1; ; step++ {
		if back, isKnown := small[value]; isKnown {
			return step*steps - back
		}

		value = own.multiply(value, giant)
	}
}

func main() {
	text := shared.ReadText()
	first := strings.Index(text, "1")

	if first < 0 {
		fmt.Println(-1)

		return
	}

	polynomial, _ := strconv.ParseInt(text[first:strings.LastIndex(text, "1")+1], 2, 64)
	fmt.Println(first+1, first+1+orderOf(int(polynomial)))
}
