package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
	"slices"
)

// sumsOf gives the sorted sums of the parts of each set.
func sumsOf(list []int) [][]int {
	all := [][]int{{0}}

	for mask := 1; mask < 1<<len(list); mask++ {
		own := list[bits.TrailingZeros(uint(mask))]
		before := all[mask&(mask-1)]
		merged := make([]int, 0, 2*len(before))
		first, second := 0, 0

		for first < len(before) || second < len(before) {
			if second == len(before) || first < len(before) && before[first] <= before[second]+own {
				merged = append(merged, before[first])
				first++
			} else {
				merged = append(merged, before[second]+own)
				second++
			}
		}

		all = append(all, merged)
	}

	return all
}

// isGood says if a set can be cleared with one step less than it has numbers: two of its parts have to be near enough.
func isGood(numbers []int, mask int, first, second []int) bool {
	sum, count := 0, 0

	for index, number := range numbers {
		if mask>>index&1 == 1 {
			sum += number
			count++
		}
	}
	if (shared.Abs(sum)+count)%2 == 0 {
		return false
	}

	needed := 1

	if shared.Abs(sum) < count {
		needed = 3
	}

	above, below, found := len(second), len(second), 0

	for _, one := range first {
		for above > 0 && 2*(one+second[above-1]) >= sum+count {
			above--
		}

		for below > 0 && 2*(one+second[below-1]) > sum-count {
			below--
		}

		found += above - below

		if found >= needed {
			return true
		}
	}

	return false
}

func main() {
	shared.ReadInt()
	numbers := slices.DeleteFunc(shared.ReadInts(), func(number int) bool { return number == 0 })
	half := len(numbers) / 2
	low, high := sumsOf(numbers[:half]), sumsOf(numbers[half:])
	all := 1<<len(numbers) - 1
	groups := make([]int, all+1)

	for mask := 1; mask <= all; mask++ {
		if groups[mask] > 0 || !isGood(numbers, mask, low[mask&(1<<half-1)], high[mask>>half]) {
			continue
		}

		rest := all ^ mask

		for part := rest; ; part = (part - 1) & rest {
			groups[part|mask] = max(groups[part|mask], groups[part]+1)

			if part == 0 {
				break
			}
		}
	}

	fmt.Println(len(numbers) - groups[all])
}
