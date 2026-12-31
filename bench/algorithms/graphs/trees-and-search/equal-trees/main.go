package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

// ancestors gives the set of the vertices above each one.
func ancestors(parents []int) []uint {
	masks := make([]uint, len(parents)+1)

	for vertex := range masks {
		for place := vertex; place != 0; {
			place = parents[place-1] - 1
			masks[vertex] |= 1 << place
		}
	}

	return masks
}

// conflicts are the vertices that can not stay together with each one.
type conflicts []uint

func newConflicts(first, second []uint) conflicts {
	masks := make(conflicts, len(first))

	for vertex := range masks {
		for other := range masks {
			if (first[vertex]^second[vertex])>>other&1 == 1 {
				masks[other] |= 1 << vertex
				masks[vertex] |= 1 << other
			}
		}
	}

	return masks
}

// largest gives the most vertices without a conflict among the allowed ones.
func (c conflicts) largest(allowed uint) int {
	if allowed == 0 {
		return 0
	}

	worst, worstDegree := 0, 0

	for vertex, mask := range c {
		if allowed>>vertex&1 == 0 {
			continue
		}

		degree := bits.OnesCount(mask & allowed)

		if degree <= 1 {
			return 1 + c.largest(allowed&^(mask|1<<vertex))
		}
		if degree > worstDegree {
			worst, worstDegree = vertex, degree
		}
	}

	without := allowed &^ (1 << worst)

	return max(c.largest(without), 1+c.largest(without&^c[worst]))
}

func main() {
	count := shared.ReadInt()
	first, second := ancestors(shared.ReadInts()), ancestors(shared.ReadInts())
	left := newConflicts(first, second).largest(1<<count - 1)
	fmt.Println(2 * (count - left))
}
