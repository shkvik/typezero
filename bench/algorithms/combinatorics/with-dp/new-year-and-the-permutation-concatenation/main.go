package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	size := shared.ReadInt()
	share, lost := 1, 0

	for factor := size; factor > 1; factor-- {
		share = share * factor % modulo
		lost = (lost + share) % modulo
	}

	fmt.Println((share*size - lost + modulo) % modulo)
}
