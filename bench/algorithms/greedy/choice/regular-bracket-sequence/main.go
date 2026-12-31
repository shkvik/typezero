package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	opened := shared.ReadInt()
	shared.ReadInt()
	mixed := shared.ReadInt()
	closed := shared.ReadInt()

	if opened == closed && (mixed == 0 || opened > 0) {
		fmt.Println(1)
	} else {
		fmt.Println(0)
	}
}
