package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	red, green := shared.ReadPair()
	least := min(red, green)
	ways := make([]int, least+1)
	ways[0] = 1
	used := 0

	for level := 1; used+level <= red+green; level++ {
		used += level

		for taken := least; taken >= level; taken-- {
			ways[taken] = (ways[taken] + ways[taken-level]) % modulo
		}
	}

	fmt.Println(shared.Sum(ways[max(0, used-max(red, green)):]) % modulo)
}
