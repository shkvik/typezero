package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	houses, near := shared.ReadPair()
	fmt.Println(shared.Power(near, near-1, modulo) * shared.Power(houses-near, houses-near, modulo) % modulo)
}
