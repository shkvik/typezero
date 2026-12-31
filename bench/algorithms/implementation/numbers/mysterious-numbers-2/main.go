package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	now, next, index := shared.ReadTriple()

	for range index {
		now, next = next, now+next
	}

	fmt.Println(now)
}
