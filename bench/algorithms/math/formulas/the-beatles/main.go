package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func gcd(first, second int) int {
	if second == 0 {
		return first
	}

	return gcd(second, first%second)
}

func main() {
	restaurants, gap := shared.ReadPair()
	a, b := shared.ReadPair()
	circle := restaurants * gap
	fewest, most := math.MaxInt, 0

	for _, shift := range []int{a + b, a - b, b - a, -a - b} {
		for index := 0; index <= restaurants; index++ {
			step := shift + index*gap

			if step > 0 {
				stops := circle / gcd(step, circle)
				fewest = min(fewest, stops)
				most = max(most, stops)
			}
		}
	}

	fmt.Println(fewest, most)
}
