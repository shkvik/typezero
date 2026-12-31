package main

import (
	"algorithms/shared"
	"fmt"
)

const far = 1_000_000_000_000_000_000

type pack struct{ size, pace, price int }

func readPack() pack {
	size, pace, price := shared.ReadTriple()

	return pack{size, pace, price}
}

func cheapest(bytes, time, pace int, first, second pack) int {
	best := far

	for count := 0; ; count++ {
		loaded := min(bytes, count*first.size)
		left := bytes - loaded
		rest := time - loaded*first.pace
		paid := count * first.price

		if rest < 0 {
			break
		}

		gain := pace - second.pace

		if left*pace <= rest {
			best = min(best, paid)
		} else if gain > 0 {
			needed := (left*pace - rest + gain - 1) / gain

			if needed <= left {
				best = min(best, paid+(needed+second.size-1)/second.size*second.price)
			}
		}
		if left == 0 {
			break
		}
	}

	return best
}

func main() {
	bytes, time, pace := shared.ReadTriple()
	one, other := readPack(), readPack()
	best := min(cheapest(bytes, time, pace, one, other), cheapest(bytes, time, pace, other, one))

	if best == far {
		best = -1
	}

	fmt.Println(best)
}
