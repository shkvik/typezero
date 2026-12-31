package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left, right, both := shared.ReadTriple()
	fmt.Println(2 * min(min(left, right)+both, (left+right+both)/2))
}
