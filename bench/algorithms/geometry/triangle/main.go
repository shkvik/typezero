package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func isRight(points []int) bool {
	squared := func(one, other int) int {
		x, y := points[2*one]-points[2*other], points[2*one+1]-points[2*other+1]

		return x*x + y*y
	}

	sides := []int{squared(0, 1), squared(1, 2), squared(0, 2)}
	slices.Sort(sides)

	return sides[0] > 0 && sides[0]+sides[1] == sides[2]
}

func main() {
	points := shared.ReadInts()

	if isRight(points) {
		fmt.Println("RIGHT")

		return
	}

	for index := range points {
		for _, step := range []int{1, -1} {
			points[index] += step

			if isRight(points) {
				fmt.Println("ALMOST")

				return
			}

			points[index] -= step
		}
	}

	fmt.Println("NEITHER")
}
