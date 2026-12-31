package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func ways(size int) int {
	now, next := 1, 1

	for range size {
		now, next = next, (now+next)%modulo
	}

	return now
}

func main() {
	rows, columns := shared.ReadPair()
	fmt.Println(2 * (ways(rows) + ways(columns) - 1 + modulo) % modulo)
}
