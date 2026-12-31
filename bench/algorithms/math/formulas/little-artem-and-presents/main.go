package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	stones := shared.ReadInt()
	fmt.Println(stones/3*2 + min(stones%3, 1))
}
