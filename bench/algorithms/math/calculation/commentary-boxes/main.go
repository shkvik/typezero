package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	boxes, delegations, build, demolish := numbers[0], numbers[1], numbers[2], numbers[3]
	extra := boxes % delegations
	fmt.Println(min(extra*demolish, (delegations-extra)*build))
}
