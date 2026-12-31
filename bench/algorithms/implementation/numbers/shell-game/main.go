package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	moves := shared.ReadInt() % 6
	shell := shared.ReadInt()

	for ; moves > 0; moves-- {
		left := 1 - moves%2

		if shell == left {
			shell = left + 1
		} else if shell == left+1 {
			shell = left
		}
	}

	fmt.Println(shell)
}
