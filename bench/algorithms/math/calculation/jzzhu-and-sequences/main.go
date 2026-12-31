package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	const modulo = 1_000_000_007
	x, y := shared.ReadPair()
	values := []int{x, y, y - x, -x, -y, x - y}
	fmt.Println((values[(shared.ReadInt()-1)%6]%modulo + modulo) % modulo)
}
