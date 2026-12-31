package main

import (
	"algorithms/shared"
	"cmp"
	"fmt"
)

func main() {
	startX, startY := shared.ReadPair()
	turnX, turnY := shared.ReadPair()
	endX, endY := shared.ReadPair()
	cross := (turnX-startX)*(endY-turnY) - (turnY-startY)*(endX-turnX)
	fmt.Println([]string{"RIGHT", "TOWARDS", "LEFT"}[cmp.Compare(cross, 0)+1])
}
