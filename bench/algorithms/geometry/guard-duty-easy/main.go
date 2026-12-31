package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	ships, bases := shared.ReadPair()

	if ships == bases {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
