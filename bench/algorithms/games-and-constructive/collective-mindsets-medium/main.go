package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	people := shared.ReadInt()
	safe := 1

	for people%2 == 0 && safe*2 <= people {
		safe *= 2
	}

	fmt.Println((people - safe) / 2)
}
