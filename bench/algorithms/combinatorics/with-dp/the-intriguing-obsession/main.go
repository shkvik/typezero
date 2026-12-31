package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func bridges(factorials *shared.Factorials, one, other int) int {
	ways := 0

	for count := 0; count <= min(one, other); count++ {
		ways = (ways + factorials.Choose(one, count)*factorials.Arrange(other, count)) % modulo
	}

	return ways
}

func main() {
	a, b, c := shared.ReadTriple()
	factorials := shared.NewFactorials(5000, modulo)
	first := bridges(factorials, a, b) * bridges(factorials, b, c) % modulo
	fmt.Println(first * bridges(factorials, a, c) % modulo)
}
