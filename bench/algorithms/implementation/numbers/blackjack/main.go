package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rest := shared.ReadInt() - 10

	switch {
	case rest == 10:
		fmt.Println(15)
	case rest >= 1 && rest <= 11:
		fmt.Println(4)
	default:
		fmt.Println(0)
	}
}
