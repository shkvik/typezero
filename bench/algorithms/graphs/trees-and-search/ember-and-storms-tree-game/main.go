package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, degree, modulo := shared.ReadTriple()
	choose := make([][]int, size+1)

	for row := range choose {
		choose[row] = make([]int, size+1)
		choose[row][0] = 1 % modulo

		for taken := 1; taken <= row; taken++ {
			choose[row][taken] = (choose[row-1][taken-1] + choose[row-1][taken]) % modulo
		}
	}

	// The trees where labels grow from the root, by the size and the children of the root.
	ways := make([][]int, size+1)

	for whole := range ways {
		ways[whole] = make([]int, degree+1)
	}

	inner := []int{0, 1 % modulo}
	ways[1][0] = 1 % modulo

	for whole := 2; whole <= size; whole++ {
		for part := 1; part < whole; part++ {
			share := choose[whole-2][part-1] * inner[part] % modulo

			for children := 1; children <= degree; children++ {
				ways[whole][children] = (ways[whole][children] + ways[whole-part][children-1]*share) % modulo
			}
		}

		inner = append(inner, shared.Sum(ways[whole][:degree])%modulo)
	}

	trees := 0

	for above := range size {
		for up := range degree + 1 {
			for down := range degree - up + 1 {
				if down != 1 {
					trees = (trees + ways[above+1][up]*ways[size-above][down]) % modulo
				}
			}
		}
	}

	fmt.Println(2 * size * (size - 1) % modulo * trees % modulo)
}
