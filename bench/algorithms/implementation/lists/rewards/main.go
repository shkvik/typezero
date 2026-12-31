package main

import (
	"algorithms/shared"
	"fmt"
)

func shelvesFor(room int) int {
	return (shared.Sum(shared.ReadInts()) + room - 1) / room
}

func main() {
	needed := shelvesFor(5) + shelvesFor(10)

	if needed <= shared.ReadInt() {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
