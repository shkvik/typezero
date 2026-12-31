package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	length, colors := shared.ReadPair()

	if length == 1 || colors == 1 {
		fmt.Println(1)

		return
	}

	shares, sums := []int{1}, []int{1}

	for index := 1; index <= length; index++ {
		share := shares[index-1] * shared.Power(index, modulo-2, modulo) % modulo
		shares = append(shares, share)

		if index%2 == 1 {
			share = modulo - share
		}

		sums = append(sums, (sums[index-1]+share)%modulo)
	}

	patterns := func(size int) int {
		most := min(size, colors)
		total := 0

		for used := 1; used <= most; used++ {
			own := shared.Power(used, size, modulo) * shares[used] % modulo
			total = (total + own*sums[most-used]) % modulo
		}

		return total
	}

	signs := make([]int, length+1)
	signs[1] = 1
	answer := 0

	for factor := 1; factor < length; factor++ {
		if signs[factor] == 0 {
			continue
		}

		for number := 2 * factor; number <= length; number += factor {
			signs[number] -= signs[factor]
		}

		answer += signs[factor] * (patterns((length+factor-1)/factor) - 1)
	}

	fmt.Println((answer%modulo + modulo) % modulo)
}
