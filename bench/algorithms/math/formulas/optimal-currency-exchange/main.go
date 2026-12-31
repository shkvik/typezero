package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rubles := shared.ReadInt()
	dollar := shared.ReadInt()
	euro := 5 * shared.ReadInt()
	best := rubles

	for bills := 0; bills*euro <= rubles; bills++ {
		best = min(best, (rubles-bills*euro)%dollar)
	}

	fmt.Println(best)
}
