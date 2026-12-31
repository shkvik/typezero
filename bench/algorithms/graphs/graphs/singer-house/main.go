package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// pathsIn counts the ways to choose one path in a house of such a height.
func pathsIn(height int) int {
	// The ways to choose so many paths that do not touch.
	ways := []int{1, 1}

	for level := 2; level <= height; level++ {
		most := height - level + 2
		both := make([]int, most+1)

		for left, first := range ways {
			for right, second := range ways {
				if left+right > most {
					break
				}

				both[left+right] += first * second % modulo
			}
		}

		next := make([]int, most+2)

		for count, sum := range both {
			pairs := sum % modulo
			next[count] += pairs * (2*count + 1)
			next[count+1] += pairs

			if count > 0 {
				next[count-1] += pairs * (count * (count - 1) % modulo)
			}
		}

		ways = next[:most+1]

		for index := range ways {
			ways[index] %= modulo
		}
	}

	return ways[1]
}

func main() {
	fmt.Println(pathsIn(shared.ReadInt()))
}
