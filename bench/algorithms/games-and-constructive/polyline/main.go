package main

import (
	"algorithms/shared"
	"fmt"
)

type point struct {
	x, y int
}

func isOutside(value, one, other int) bool {
	return value <= min(one, other) || value >= max(one, other)
}

func segments(points [3]point) int {
	a, b, c := points[0], points[1], points[2]

	if a.x == b.x && b.x == c.x || a.y == b.y && b.y == c.y {
		return 1
	}

	for index, one := range points {
		other, third := points[(index+1)%3], points[(index+2)%3]
		if one.x == other.x && isOutside(third.y, one.y, other.y) ||
			one.y == other.y && isOutside(third.x, one.x, other.x) {
			return 2
		}
	}

	return 3
}

func main() {
	var points [3]point

	for index := range points {
		points[index].x, points[index].y = shared.ReadPair()
	}

	fmt.Println(segments(points))
}
