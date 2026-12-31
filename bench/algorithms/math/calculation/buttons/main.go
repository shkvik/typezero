package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	buttons := shared.ReadInt()
	pushes := 0

	for place := 1; place <= buttons; place++ {
		pushes += (buttons-place)*place + 1
	}

	fmt.Println(pushes)
}
