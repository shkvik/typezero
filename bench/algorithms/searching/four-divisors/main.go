package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	most := shared.ReadInt()
	middle := int(math.Sqrt(float64(most)))

	for middle*middle > most {
		middle--
	}

	small, large := make([]int, middle+1), make([]int, middle+1)

	for value := 1; value <= middle; value++ {
		small[value] = value - 1
		large[value] = most/value - 1
	}

	primes := []int{}

	for prime := 2; prime <= middle; prime++ {
		before := small[prime-1]

		if small[prime] == before {
			continue
		}

		primes = append(primes, prime)
		square, rest := prime*prime, most/prime

		for part := 1; part <= min(middle, most/square); part++ {
			if own := part * prime; own <= middle {
				large[part] += before - large[own]
			} else {
				large[part] += before - small[rest/part]
			}
		}

		for value := middle; value >= square; value-- {
			small[value] += before - small[value/prime]
		}
	}

	total := 0

	for index, prime := range primes {
		if prime*prime*prime <= most {
			total++
		}

		total += large[prime] - index - 1
	}

	fmt.Println(total)
}
