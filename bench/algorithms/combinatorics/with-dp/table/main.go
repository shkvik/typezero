package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size, columns, points := shared.ReadTriple()
	factorials := shared.NewFactorials(size, modulo)
	ways := make([]int, points+1)
	ways[0] = 1

	for column := range size {
		repeats := (columns - column + size - 1) / size
		fills, next := make([]int, size+1), make([]int, points+1)

		for count := range fills {
			fills[count] = shared.Power(factorials.Choose(size, count), repeats, modulo)
		}

		for sum := 0; sum <= min(points, (column+1)*size); sum++ {
			for count := 0; count <= min(size, sum); count++ {
				next[sum] = (next[sum] + ways[sum-count]*fills[count]) % modulo
			}
		}

		ways = next
	}

	fmt.Println(ways[points])
}
