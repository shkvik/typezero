package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	first, second := shared.ReadInts()[1:], shared.ReadInts()[1:]

	for fights := range 100_000 {
		if len(second) == 0 {
			fmt.Println(fights, 1)

			return
		}
		if len(first) == 0 {
			fmt.Println(fights, 2)

			return
		}

		one, other := first[0], second[0]
		first, second = first[1:], second[1:]

		if one > other {
			first = append(first, other, one)
		} else {
			second = append(second, one, other)
		}
	}

	fmt.Println(-1)
}
