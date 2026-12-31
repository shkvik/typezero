package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	sticks, taken := shared.ReadPair()

	if sticks/taken%2 == 1 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
