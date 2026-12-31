package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	lemons := shared.ReadInt()
	apples := shared.ReadInt() / 2
	pears := shared.ReadInt() / 4
	fmt.Println(7 * min(lemons, apples, pears))
}
