package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	points, area := shared.ReadPair()
	fmt.Println((area + points - 1) / points)
}
