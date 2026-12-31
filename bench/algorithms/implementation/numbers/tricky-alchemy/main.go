package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	yellow, blue := shared.ReadPair()
	x, y, z := shared.ReadTriple()
	fmt.Println(max(0, 2*x+y-yellow) + max(0, y+3*z-blue))
}
