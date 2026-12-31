package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	rides, pack, single, special := numbers[0], numbers[1], numbers[2], numbers[3]
	fmt.Println(min(rides*single, rides/pack*special+min(special, rides%pack*single)))
}
