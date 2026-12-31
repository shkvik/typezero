package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	pegs, modulo := shared.ReadPair()
	factorials := shared.NewFactorials(pegs, modulo)
	half := pegs / 2
	total := 0

	for run := half; run < 2*half; run++ {
		free := max(0, pegs-run-2)

		for removed := 0; removed <= free; removed++ {
			orders := factorials.Choose(free, removed) * factorials.Of(run-1+removed) % modulo
			total = (total + orders*(2*half-run)) % modulo
		}
	}

	fmt.Println(total * pegs % modulo)
}
