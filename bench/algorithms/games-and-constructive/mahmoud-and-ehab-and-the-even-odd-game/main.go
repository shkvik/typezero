package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	if shared.ReadInt()%2 == 0 {
		fmt.Println("Mahmoud")
	} else {
		fmt.Println("Ehab")
	}
}
