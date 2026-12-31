package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func divisorsOf(value int) []int {
	divisors := []int{}

	for divisor := 1; divisor*divisor <= value; divisor++ {
		if value%divisor != 0 {
			continue
		}

		divisors = append(divisors, divisor)

		if divisor*divisor != value {
			divisors = append(divisors, value/divisor)
		}
	}

	return divisors
}

type limits struct {
	a, b, n int
}

// count gives the triples with a divisor of a number of nines, a part of a power of ten and a scale of a.
func (most limits) count(nines, divisor, part, scale, first int) int {
	extra := first*part - divisor*scale

	if common(divisor*scale, nines) != divisor {
		return 0
	}

	found := 0

	for times := 1; scale*times*first < most.a && extra*scale*times < part; times++ {
		both := scale * times
		own := times * nines / divisor
		n := first * extra * own

		if 10*extra*both < part || n >= most.n || n > nines || 10*n <= nines {
			continue
		}

		for whole := 10; whole <= 100_000; whole *= 10 {
			if whole%part != 0 {
				continue
			}

			free := whole / part
			second := extra * free

			if second*both < most.b && common(free, own) == 1 && common(first, second) == 1 {
				found++
			}
		}
	}

	return found
}

func main() {
	a, b, n := shared.ReadTriple()
	most := limits{a, b, n}
	parts := divisorsOf(100_000)
	triples := 0

	for nines := 9; nines < 1_000_000_000; nines = nines*10 + 9 {
		for _, divisor := range divisorsOf(nines) {
			for _, part := range parts {
				for scale := 1; scale < a; scale++ {
					first := divisor*scale/part + 1

					if first*scale >= a {
						break
					}
					if (first*part-divisor*scale)*scale < part {
						triples += most.count(nines, divisor, part, scale, first)
					}
				}
			}
		}
	}

	fmt.Println(triples)
}
