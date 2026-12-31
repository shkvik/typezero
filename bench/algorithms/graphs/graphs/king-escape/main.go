package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	queenX, queenY := shared.ReadPair()
	fromX, fromY := shared.ReadPair()
	toX, toY := shared.ReadPair()

	if (fromX < queenX) == (toX < queenX) && (fromY < queenY) == (toY < queenY) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
