package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	employees := shared.ReadInt()
	ways := 0

	for leaders := 1; leaders < employees; leaders++ {
		if employees%leaders == 0 {
			ways++
		}
	}

	fmt.Println(ways)
}
