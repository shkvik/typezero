package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	if shared.ReadInt() == 2 {
		fmt.Println(2)
	} else {
		fmt.Println(1)
	}
}
