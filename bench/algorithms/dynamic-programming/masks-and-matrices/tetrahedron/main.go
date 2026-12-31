package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	home, away := 1, 0

	for range shared.ReadInt() {
		home, away = 3*away%modulo, (home+2*away)%modulo
	}

	fmt.Println(home)
}
