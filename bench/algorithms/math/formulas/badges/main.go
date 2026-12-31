package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	boys := shared.ReadInt()
	girls := shared.ReadInt()
	players := shared.ReadInt()
	fmt.Println(min(boys, players) - max(0, players-girls) + 1)
}
