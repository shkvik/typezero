package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	side := shared.ReadInt() - 2
	fmt.Println(side * side)
}
