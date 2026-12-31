package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func ordersOf(x, y, z int) int {
	switch {
	case x == y && y == z:
		return 1
	case x == y || y == z:
		return 3
	}

	return 6
}

func count(volume int) int {
	ways := 0

	for x := 2; x*x*x <= volume; x++ {
		if volume%x != 0 {
			continue
		}

		rest := volume / x
		y := int(math.Sqrt(float64(rest))) + 1

		for y*y > rest {
			y--
		}

		for ; y >= x && rest/y < x+y; y-- {
			z := rest / y

			if rest%y == 0 && (x+y+z)%2 == 0 {
				ways += ordersOf(x, y, z)
			}
		}
	}

	return ways
}

func main() {
	missing := shared.ReadInt()

	if missing%3 != 0 {
		fmt.Println(0)

		return
	}

	fmt.Println(count(missing / 3))
}
