package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	columns, blocked := shared.ReadPair()
	factorials := shared.NewFactorials(2*columns, modulo)
	counts := []int{0}
	some := 0

	for paths := 1; paths <= columns; paths++ {
		free := columns - 1 - paths
		inner := free * factorials.Choose(free-1, blocked-2)
		count := (inner + 2*factorials.Choose(free, blocked-1)) % modulo
		counts = append(counts, count)
		some += count
	}

	all := factorials.Choose(2*columns-2, blocked)
	counts[0] = ((all-some)%modulo + modulo) % modulo

	for _, count := range counts {
		fmt.Print(count, " ")
	}
}
