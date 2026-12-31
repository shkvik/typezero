package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size := shared.ReadInt()
	fmt.Println((shared.Power(27, size, modulo) - shared.Power(7, size, modulo) + modulo) % modulo)
}
