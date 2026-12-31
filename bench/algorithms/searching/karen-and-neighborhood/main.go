package main

import (
	"algorithms/shared"
	"fmt"
)

// settled says how many people settle at least at a distance from the others on a free part of the street.
func settled(length, distance int) int {
	known := map[int]int{}
	var count func(size int) int
	count = func(size int) int {
		middle := (size + 1) / 2

		if middle < distance || size <= 0 {
			return 0
		}
		if ready, ok := known[size]; ok {
			return ready
		}

		own := 1 + count(middle-1) + count(size-middle)
		known[size] = own

		return own
	}

	return count(length)
}

func find(houses, person int) int {
	if person == 1 {
		return 1
	}
	if person == 2 {
		return houses
	}

	wanted := person - 2
	low, high := 1, houses

	for high-low > 1 {
		middle := low + (high-low)/2

		if settled(houses-2, middle) >= wanted {
			low = middle
		} else {
			high = middle
		}
	}

	rank := wanted - settled(houses-2, low+1)
	left, length := 1, houses-2

	for {
		middle := (length + 1) / 2

		if middle <= low {
			if low == 1 {
				return left + rank
			}

			return left + middle
		}

		first := settled(middle-1, low) - settled(middle-1, low+1)

		if rank <= first {
			length = middle - 1
		} else {
			rank -= first
			left += middle
			length -= middle
		}
	}
}

func main() {
	fmt.Println(find(shared.ReadPair()))
}
