package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	own, other := shared.ReadPair()
	count := 1

	for own >= count {
		own, other = other, own-count
		count++
	}
	if count%2 == 1 {
		fmt.Println("Vladik")
	} else {
		fmt.Println("Valera")
	}
}
