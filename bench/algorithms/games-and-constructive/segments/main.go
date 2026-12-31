package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()
	fmt.Println((size + 1) / 2 * ((size + 2) / 2))
}
