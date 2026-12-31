package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	watching := 3

	for range shared.ReadInt() {
		winner := shared.ReadInt()

		if winner == watching {
			fmt.Println("NO")

			return
		}

		watching = 6 - winner - watching
	}

	fmt.Println("YES")
}
