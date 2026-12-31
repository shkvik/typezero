package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	people, pens, notebooks := shared.ReadTriple()

	if min(pens, notebooks) >= people {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
