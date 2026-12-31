package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	area, left, bottom, right, top := 0, math.MaxInt, math.MaxInt, 0, 0

	for range shared.ReadInt() {
		corners := shared.ReadInts()
		area += (corners[2] - corners[0]) * (corners[3] - corners[1])
		left, bottom = min(left, corners[0]), min(bottom, corners[1])
		right, top = max(right, corners[2]), max(top, corners[3])
	}

	width, height := right-left, top-bottom

	if width == height && area == width*height {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
