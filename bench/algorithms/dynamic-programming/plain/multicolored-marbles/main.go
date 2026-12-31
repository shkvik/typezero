package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	own, other := 0, 0

	for range shared.ReadInt() {
		own, other = other, (own+other+1)%modulo
	}

	fmt.Println((own + other) % modulo)
}
