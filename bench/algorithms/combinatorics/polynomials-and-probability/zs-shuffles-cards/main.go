package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	cards, jokers := shared.ReadPair()
	inverses := []int{0, 1}
	harmonic := 1

	for index := 2; index <= max(cards, jokers+1); index++ {
		own := (modulo - modulo/index) * inverses[modulo%index] % modulo
		inverses = append(inverses, own)

		if index <= cards {
			harmonic = (harmonic + own) % modulo
		}
	}

	draws := cards*inverses[jokers+1]%modulo + 1
	fmt.Println(draws * ((jokers*harmonic + 1) % modulo) % modulo)
}
