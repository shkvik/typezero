package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	inches := (shared.ReadInt() + 1) / 3
	fmt.Println(inches/12, inches%12)
}
