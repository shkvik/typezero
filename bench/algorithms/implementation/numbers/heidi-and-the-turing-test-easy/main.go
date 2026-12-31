package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type point struct{ x, y int }

func isAlone(others []point) bool {
	left, right, low, high := 100, 0, 100, 0

	for _, other := range others {
		left, right = min(left, other.x), max(right, other.x)
		low, high = min(low, other.y), max(high, other.y)
	}

	for _, other := range others {
		if other.x != left && other.x != right && other.y != low && other.y != high {
			return false
		}
	}

	return right-left == high-low
}

func main() {
	points := make([]point, 4*shared.ReadInt()+1)

	for index := range points {
		points[index].x, points[index].y = shared.ReadPair()
	}

	for index, own := range points {
		if isAlone(slices.Concat(points[:index], points[index+1:])) {
			fmt.Println(own.x, own.y)

			return
		}
	}
}
