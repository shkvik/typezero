package main

import (
	"algorithms/shared"
	"fmt"
)

func count(value, most int) int {
	if value > most {
		return 0
	}

	return 1 + count(value*10, most) + count(value*10+1, most)
}

func main() {
	fmt.Println(count(1, shared.ReadInt()))
}
