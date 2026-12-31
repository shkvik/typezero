package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	spots, trees, height := shared.ReadTriple()
	factorials := shared.NewFactorials(spots+trees, modulo)
	free := spots - (height+1)*trees
	alleys := 0

	for count := 0; count <= trees && count*height <= free; count++ {
		chosen := factorials.Choose(trees, count) * shared.Power(2, trees-count, modulo) % modulo
		part := chosen * factorials.Choose(free-count*height+trees, trees) % modulo

		if count%2 == 1 {
			part = modulo - part
		}

		alleys = (alleys + part) % modulo
	}

	fmt.Println(alleys)
}
