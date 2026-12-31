package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rest := shared.ReadInt() % 4

	if rest == 1 || rest == 2 {
		fmt.Println(1)
	} else {
		fmt.Println(0)
	}
}
