package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	players := shared.ReadInt()
	games := 0

	for now, next := 1, 2; next <= players; now, next = next, now+next {
		games++
	}

	fmt.Println(games)
}
