package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_853

func main() {
	ups, downs := shared.ReadPair()
	factorials := shared.NewFactorials(ups+downs, modulo)
	total := 0

	for level := 1; level <= ups; level++ {
		total += factorials.Choose(ups+downs, max(ups, downs+level))
	}

	fmt.Println(total % modulo)
}
