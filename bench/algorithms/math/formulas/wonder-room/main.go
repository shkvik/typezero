package main

import (
	"algorithms/shared"
	"fmt"
)

func bestRoom(students, first, second int) (int, int) {
	needed := 6 * students

	if first*second >= needed {
		return first, second
	}
	if first > second {
		other, one := bestRoom(students, second, first)

		return one, other
	}

	bestOne, bestOther := first, needed

	for one := first; ; one++ {
		other := max(second, (needed+one-1)/one)

		if one*other < bestOne*bestOther {
			bestOne, bestOther = one, other
		}
		if one*one >= needed {
			return bestOne, bestOther
		}
	}
}

func main() {
	one, other := bestRoom(shared.ReadTriple())
	fmt.Println(one * other)
	fmt.Println(one, other)
}
