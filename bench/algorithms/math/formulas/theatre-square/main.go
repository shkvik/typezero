package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	width, height, stone := shared.ReadTriple()
	stonesFor := func(side int) int { return (side + stone - 1) / stone }
	fmt.Println(stonesFor(width) * stonesFor(height))
}
