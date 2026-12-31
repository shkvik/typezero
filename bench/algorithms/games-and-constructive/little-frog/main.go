package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	mounds := shared.ReadInt()

	for step := range mounds {
		if step%2 == 0 {
			fmt.Print(step/2+1, " ")
		} else {
			fmt.Print(mounds-step/2, " ")
		}
	}
}
