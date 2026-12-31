package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	games := shared.ReadInts()
	best := 0

	for split := 0; split <= len(games); split++ {
		kept := 0

		for index, game := range games {
			if index < split && game == 0 || index >= split && game == 1 {
				kept++
			}
		}

		best = max(best, kept)
	}

	fmt.Println(best)
}
