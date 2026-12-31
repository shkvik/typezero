package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size := shared.ReadInt()
	row := []int{1}

	for range size {
		next := []int{row[len(row)-1]}

		for index, own := range row {
			next = append(next, (next[index]+own)%modulo)
		}

		row = next
	}

	fmt.Println((row[size] - row[0] + modulo) % modulo)
}
