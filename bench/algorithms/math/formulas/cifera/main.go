package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	base := shared.ReadInt()
	number := shared.ReadInt()
	value := base
	importance := 0

	for value < number {
		value *= base
		importance++
	}
	if value == number {
		fmt.Println("YES")
		fmt.Println(importance)
	} else {
		fmt.Println("NO")
	}
}
