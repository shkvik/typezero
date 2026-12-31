package main

import (
	"algorithms/shared"
	"fmt"
)

func band(value, size int) int {
	if value >= 0 {
		return value / size
	}

	return -((-value + size - 1) / size)
}

func main() {
	numbers := shared.ReadInts()
	a, b := 2*numbers[0], 2*numbers[1]
	x1, y1, x2, y2 := numbers[2], numbers[3], numbers[4], numbers[5]
	sums := shared.Abs(band(x1+y1, a) - band(x2+y2, a))
	differences := shared.Abs(band(x1-y1, b) - band(x2-y2, b))
	fmt.Println(max(sums, differences))
}
