package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rows, columns := shared.ReadPair()
	fmt.Println(rows * columns / 2)
}
