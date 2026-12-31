package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

func main() {
	fmt.Println(bits.OnesCount(uint(shared.ReadInt())))
}
