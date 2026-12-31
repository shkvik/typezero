package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const modulo = 1_000_000_007

func main() {
	shared.ReadInt()
	steps := shared.ReadInts()
	shared.ReadInt()
	bad := shared.ReadInts()
	size := 1 << len(steps)
	sums, ways := make([]int32, size), make([]int32, size)

	for index, step := range steps {
		bit := 1 << index

		for mask := range bit {
			sums[mask|bit] = int32(min(int(sums[mask])+step, 2_000_000_000))
		}
	}

	ways[0] = 1

	for mask := 1; mask < size; mask++ {
		if slices.Contains(bad, int(sums[mask])) {
			continue
		}

		total := 0

		for left := mask; left != 0; left &= left - 1 {
			total += int(ways[mask^left&-left])
		}

		ways[mask] = int32(total % modulo)
	}

	fmt.Println(ways[size-1])
}
