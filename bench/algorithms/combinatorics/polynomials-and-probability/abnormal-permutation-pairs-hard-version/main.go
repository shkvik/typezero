package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, modulo := shared.ReadPair()
	middle := size*(size-1)/2 + size
	width := 2*middle + 1
	// The pairs of permutations by the difference of their inversions; the middle is no difference.
	counts := make([]int, width)
	counts[middle] = 1 % modulo
	answer := 0

	for length := 2; length <= size; length++ {
		reach, most := (length-1)*(length-2)/2, length*(length-1)/2
		above, sum := 0, 0

		for gap := reach; gap >= 1; gap-- {
			if gap < length {
				sum = (sum + (length-gap)*above) % modulo
			}

			above = (above + counts[middle+gap]) % modulo
		}

		answer = (answer*length + sum) % modulo
		first, next := make([]int, width), make([]int, width)
		window := 0

		for place := middle - reach; place <= middle+most; place++ {
			window = (window + counts[place] - counts[place-length] + modulo) % modulo
			first[place] = window
		}

		window = 0

		for place := middle + most; place >= middle-most; place-- {
			window = (window + first[place] - shared.At(first, place+length) + modulo) % modulo
			next[place] = window
		}

		counts = next
	}

	fmt.Println(answer)
}
