package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	bits := shared.ReadText()
	value := 0

	for _, bit := range bits {
		value = (value*2 + int(bit-'0')) % modulo
	}

	fmt.Println(value * shared.Power(2, len(bits)-1, modulo) % modulo)
}
