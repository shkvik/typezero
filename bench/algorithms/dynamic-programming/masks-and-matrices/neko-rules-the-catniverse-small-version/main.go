package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

const modulo = 1_000_000_007

func main() {
	planets, visits, reach := shared.ReadTriple()
	masks := 1 << reach
	newTable := func() [][]int {
		table := make([][]int, visits+1)

		for taken := range table {
			table[taken] = make([]int, masks)
		}

		return table
	}

	ways := newTable()
	ways[0][0] = 1

	for range planets {
		next := newTable()

		for taken, row := range ways {
			for mask, count := range row {
				moved := mask << 1 & (masks - 1)
				next[taken][moved] = (next[taken][moved] + count) % modulo

				if taken < visits {
					more := count * (bits.OnesCount(uint(mask)) + 1)
					next[taken+1][moved|1] = (next[taken+1][moved|1] + more) % modulo
				}
			}
		}

		ways = next
	}

	fmt.Println(shared.Sum(ways[visits]) % modulo)
}
