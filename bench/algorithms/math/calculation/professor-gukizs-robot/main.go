package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	x1, y1 := shared.ReadPair()
	x2, y2 := shared.ReadPair()
	fmt.Println(max(shared.Abs(x1-x2), shared.Abs(y1-y2)))
}
