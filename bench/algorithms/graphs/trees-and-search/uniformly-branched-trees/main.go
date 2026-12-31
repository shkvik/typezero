package main

import (
	"algorithms/shared"
	"fmt"
)

// repeated counts the ways to choose some of the kinds, maybe the same ones.
func repeated(kinds, times int, inverses []int, modulo int) int {
	ways := 1

	for index := range times {
		ways = ways * ((kinds + index) % modulo) % modulo
		ways = ways * inverses[index+1] % modulo
	}

	return ways
}

func main() {
	size, degree, modulo := shared.ReadTriple()

	if size <= 2 {
		fmt.Println(1)

		return
	}

	inverses := make([]int, degree+1)

	for index := range inverses {
		inverses[index] = shared.Power(index, modulo-2, modulo)
	}

	// The trees by the size and the children of the root, when all its subtrees are small enough.
	ways := make([][]int, size+1)

	for whole := range ways {
		ways[whole] = make([]int, degree+1)
	}

	ways[1][0] = 1

	for part := 1; part <= (size-1)/2; part++ {
		kinds := 1

		if part > 1 {
			kinds = ways[part][degree-1]
		}

		chosen := make([]int, degree+1)

		for times := range chosen {
			chosen[times] = repeated(kinds, times, inverses, modulo)
		}

		for whole := size; whole > part; whole-- {
			for children := degree; children >= 1; children-- {
				sum := ways[whole][children]

				for times := 1; times <= children && times*part < whole; times++ {
					sum = (sum + ways[whole-times*part][children-times]*chosen[times]) % modulo
				}

				ways[whole][children] = sum
			}
		}
	}

	total := ways[size][degree]

	if size%2 == 0 {
		total += repeated(ways[size/2][degree-1], 2, inverses, modulo)
	}

	fmt.Println(total % modulo)
}
