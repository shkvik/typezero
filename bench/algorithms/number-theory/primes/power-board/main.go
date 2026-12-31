package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rows, columns := shared.ReadPair()
	seen := make([]bool, 20*columns+1)
	distinct := []int{0}
	found := 0

	for factor := 1; factor < 20; factor++ {
		for column := 1; column <= columns; column++ {
			if !seen[factor*column] {
				seen[factor*column] = true
				found++
			}
		}

		distinct = append(distinct, found)
	}

	taken := make([]bool, rows+1)
	answer := 1

	for base := 2; base <= rows; base++ {
		if taken[base] {
			continue
		}

		powers := 0

		for value := base; value <= rows; value *= base {
			taken[value] = true
			powers++
		}

		answer += distinct[powers]
	}

	fmt.Println(answer)
}
