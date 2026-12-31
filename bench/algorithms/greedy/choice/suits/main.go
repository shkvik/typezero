package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	ties := shared.ReadInt()
	scarves := shared.ReadInt()
	vests := shared.ReadInt()
	jackets := shared.ReadInt()
	first := shared.ReadInt()
	second := shared.ReadInt()
	best := 0

	for suits := 0; suits <= min(ties, jackets); suits++ {
		rest := min(scarves, vests, jackets-suits)
		best = max(best, suits*first+rest*second)
	}

	fmt.Println(best)
}
