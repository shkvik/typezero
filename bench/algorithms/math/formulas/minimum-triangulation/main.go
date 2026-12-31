package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()
	weight := 0

	for vertex := 2; vertex < size; vertex++ {
		weight += vertex * (vertex + 1)
	}

	fmt.Println(weight)
}
