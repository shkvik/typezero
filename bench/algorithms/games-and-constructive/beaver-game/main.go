package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	logs, length, least := shared.ReadTriple()
	canGnaw := false

	for factor := 1; factor*factor <= length; factor++ {
		if length%factor == 0 {
			canGnaw = canGnaw || factor >= least && factor < length || length/factor >= least && factor > 1
		}
	}
	if logs%2 == 1 && canGnaw {
		fmt.Println("Timur")
	} else {
		fmt.Println("Marsel")
	}
}
