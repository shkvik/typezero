package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// gaps up to an end have one Grundy number.
type gaps struct {
	from, to, nimber int
}

func main() {
	count, limit := shared.ReadPair()
	ranges := []gaps{{1, 2, 0}}
	first, second := 0, 0

	for gap := 3; gap < limit; {
		for ranges[first].to < gap/3 {
			first++
		}

		for ranges[second].to < gap-gap/3 {
			second++
		}

		one, other := ranges[first], ranges[second]
		to := max(gap, min(3*one.to+2, 3*other.to/2))
		nimber := 0

		for nimber == one.nimber || nimber == other.nimber {
			nimber++
		}
		if last := &ranges[len(ranges)-1]; last.nimber == nimber {
			last.to = to
		} else {
			ranges = append(ranges, gaps{gap, to, nimber})
		}

		gap = to + 1
	}

	var totals [3]int

	for _, own := range ranges {
		low, high := limit-min(own.to, limit-1), limit-own.from

		if low <= high {
			totals[own.nimber] = (totals[own.nimber] + (low+high)*(high-low+1)/2) % modulo
		}
	}

	ways := [4]int{1}

	for range count {
		var next [4]int

		for state, own := range ways {
			for nimber, total := range totals {
				next[state^nimber] = (next[state^nimber] + own*total) % modulo
			}
		}

		ways = next
	}

	fmt.Println((ways[1] + ways[2] + ways[3]) % modulo)
}
