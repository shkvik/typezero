package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const modulo = 998_244_353

func main() {
	size, _ := shared.ReadPair()
	digits := shared.ReadInts()
	slices.Sort(digits)
	half := size / 2
	most := half * (digits[len(digits)-1] - digits[0])
	// The coefficients of a power of a polynomial, each one from the ones before it.
	inverses, counts, total := []int{0, 1}, []int{1}, 1

	for sum := 1; sum <= most; sum++ {
		if sum > 1 {
			inverses = append(inverses, (modulo-modulo/sum)*inverses[modulo%sum]%modulo)
		}

		value := 0

		for _, digit := range digits[1:] {
			if step := digit - digits[0]; step <= sum {
				value = (value + (half*step-(sum-step))*counts[sum-step]) % modulo
			}
		}

		value = (value + modulo) % modulo * inverses[sum] % modulo
		counts = append(counts, value)
		total = (total + value*value) % modulo
	}

	fmt.Println(total)
}
