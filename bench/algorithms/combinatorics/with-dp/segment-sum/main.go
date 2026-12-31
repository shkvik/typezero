package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
	"strconv"
)

const modulo = 998_244_353

// extended gives the set of digits after one more; the noughts in front do not count.
func extended(mask, digit int) int {
	if mask == 0 && digit == 0 {
		return 0
	}

	return mask | 1<<digit
}

func total(top, limit int) int {
	var counts, sums [1024]int
	border, value := 0, 0

	for _, symbol := range strconv.Itoa(top) {
		own := int(symbol - '0')
		var nextCounts, nextSums [1024]int

		for mask, count := range counts {
			for digit := range 10 {
				next := extended(mask, digit)
				nextCounts[next] = (nextCounts[next] + count) % modulo
				nextSums[next] = (nextSums[next] + sums[mask]*10 + digit*count) % modulo
			}
		}

		for digit := range own {
			next := extended(border, digit)
			nextCounts[next]++
			nextSums[next] = (nextSums[next] + value*10 + digit) % modulo
		}

		border = extended(border, own)
		value = (value*10 + own) % modulo
		counts, sums = nextCounts, nextSums
	}

	fits := func(mask int) bool { return bits.OnesCount(uint(mask)) <= limit }
	result := 0

	if fits(border) {
		result = value
	}

	for mask, sum := range sums {
		if fits(mask) {
			result += sum
		}
	}

	return result % modulo
}

func main() {
	low, high, limit := shared.ReadTriple()
	fmt.Println((total(high, limit) - total(low-1, limit) + modulo) % modulo)
}
