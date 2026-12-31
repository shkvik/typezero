package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()
	friends := make([]int, size+1)

	for index, giver := range shared.ReadInts() {
		friends[giver] = index + 1
	}

	for _, friend := range friends[1:] {
		fmt.Print(friend, " ")
	}
}
