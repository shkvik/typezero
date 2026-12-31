package main

import (
	"algorithms/shared"
	"fmt"
)

func scheme() string {
	firstRow, secondRow := shared.ReadPair()
	firstColumn, secondColumn := shared.ReadPair()
	main, side := shared.ReadPair()

	for gem := 1; gem < 10; gem++ {
		right, lower, last := firstRow-gem, firstColumn-gem, main-gem
		fits := true
		different := map[int]bool{}

		for _, own := range []int{gem, right, lower, last} {
			fits = fits && own > 0 && own < 10
			different[own] = true
		}

		rows := lower+last == secondRow && right+last == secondColumn

		if fits && len(different) == 4 && rows && right+lower == side {
			return fmt.Sprintf("%d %d\n%d %d", gem, right, lower, last)
		}
	}

	return "-1"
}

func main() {
	fmt.Println(scheme())
}
