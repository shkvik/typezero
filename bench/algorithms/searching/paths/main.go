package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()
	smallest, totient, counts := make([]int, size+1), make([]int, size+1), make([]int, size+1)
	primes := []int{}
	near, linked := 0, 0

	for number := 2; number <= size; number++ {
		if smallest[number] == 0 {
			smallest[number] = number
			totient[number] = number - 1
			primes = append(primes, number)
		}

		own := smallest[number]

		for _, prime := range primes {
			product := prime * number

			if prime > own || product > size {
				break
			}

			smallest[product] = prime

			if prime == own {
				totient[product] = totient[number] * prime
			} else {
				totient[product] = totient[number] * (prime - 1)
			}
		}

		near += number - 1 - totient[number]

		if own != number || 2*number <= size {
			counts[own]++
			linked++
		}
	}

	sums := make([]int, size+1)

	for number := 1; number <= size; number++ {
		sums[number] = sums[number-1] + counts[number]
	}

	near2 := 0

	for prime := 2; prime <= size; prime++ {
		near2 += counts[prime] * sums[size/prime]

		if prime*prime <= size {
			near2 -= counts[prime]
		}
	}

	near2 /= 2
	pairs := linked * (linked - 1) / 2
	fmt.Println(near + 2*(near2-near) + 3*(pairs-near2))
}
