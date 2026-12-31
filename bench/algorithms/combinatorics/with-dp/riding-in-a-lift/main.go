package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	var floors, start, secret, trips int
	fmt.Scan(&floors, &start, &secret, &trips)
	ways := make([]int, floors+1)
	ways[start] = 1

	for range trips {
		sums, next := make([]int, floors+1), make([]int, floors+1)

		for floor := 1; floor <= floors; floor++ {
			sums[floor] = (sums[floor-1] + ways[floor]) % modulo
		}

		for floor := 1; floor <= floors; floor++ {
			if floor == secret {
				continue
			}

			low, high := (floor+secret)/2, floors

			if floor < secret {
				low, high = 0, (floor+secret-1)/2
			}

			next[floor] = (sums[high] - sums[low] - ways[floor] + 2*modulo) % modulo
		}

		ways = next
	}

	fmt.Println(shared.Sum(ways) % modulo)
}
