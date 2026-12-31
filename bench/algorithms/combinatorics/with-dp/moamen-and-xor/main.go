package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	for range shared.ReadInt() {
		size, digits := shared.ReadPair()
		half := shared.Power(2, size-1, modulo)

		if size%2 == 1 {
			fmt.Println(shared.Power(half+1, digits, modulo))
			continue
		}

		same, all := (half+modulo-1)%modulo, 2*half%modulo
		ways, free := 1, 1

		for range digits {
			ways = (same*ways + free) % modulo
			free = free * all % modulo
		}

		fmt.Println(ways)
	}
}
