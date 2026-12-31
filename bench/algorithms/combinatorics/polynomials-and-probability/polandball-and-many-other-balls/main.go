package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"math/bits"
	"os"
)

const modulo = 998_244_353

func main() {
	balls, groups := shared.ReadPair()
	size := 2

	for size <= groups {
		size *= 2
	}

	series := shared.NewSeries(2*size, modulo)
	// The ways for so many balls and for one ball less, by the number of groups.
	now, before := make([]int, size), make([]int, size)
	now[0], now[1], before[0] = 1, 1, 1

	for bit := bits.Len(uint(balls)) - 2; bit >= 0; bit-- {
		square := series.Product(now, now, size)
		old := series.Product(before, before, size)
		both := series.Product(now, before, size)
		now, before = make([]int, size), make([]int, size)

		for place := range size {
			shifted := shared.At(old, place-1)
			now[place] = (square[place] + shifted) % modulo
			before[place] = (2*both[place] - old[place] - shifted + 2*modulo) % modulo
		}
		if balls>>bit&1 == 1 {
			next := make([]int, size)

			for place := range size {
				next[place] = (now[place] + shared.At(now, place-1) + shared.At(before, place-1)) % modulo
			}

			now, before = next, now
		}
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for _, value := range now[1:min(size, groups+1)] {
		fmt.Fprint(out, value, " ")
	}
}
