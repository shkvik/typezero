package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	x1, y1 := shared.ReadPair()
	x2, y2 := shared.ReadPair()
	width := max(1, shared.Abs(x1-x2)) + 1
	height := max(1, shared.Abs(y1-y2)) + 1
	fmt.Println(2 * (width + height))
}
