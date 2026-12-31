package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	up, down, unknown := shared.ReadTriple()

	switch {
	case up > down+unknown:
		fmt.Println("+")
	case down > up+unknown:
		fmt.Println("-")
	case up == down && unknown == 0:
		fmt.Println("0")
	default:
		fmt.Println("?")
	}
}
