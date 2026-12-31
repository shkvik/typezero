package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

func main() {
	low, high := shared.ReadPair()
	fmt.Println(1<<bits.Len(uint(low^high)) - 1)
}
