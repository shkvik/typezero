package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	stations, x, y := numbers[0], numbers[2], numbers[4]
	daniel, vlad := numbers[1], numbers[3]
	isMet := false

	for daniel != x && vlad != y {
		daniel = daniel%stations + 1
		vlad = (vlad+stations-2)%stations + 1
		isMet = isMet || daniel == vlad
	}
	if isMet {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
