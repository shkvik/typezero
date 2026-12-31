package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	queue := []string{"Sheldon", "Leonard", "Penny", "Rajesh", "Howard"}
	left := shared.ReadInt() - 1
	copies := 1

	for left >= copies*len(queue) {
		left -= copies * len(queue)
		copies *= 2
	}

	fmt.Println(queue[left/copies])
}
