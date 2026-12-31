package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	lights, _ := shared.ReadPair()
	buttons := shared.ReadInts()

	for light := 1; light <= lights; light++ {
		turned := slices.IndexFunc(buttons, func(button int) bool { return button <= light })
		fmt.Print(buttons[turned], " ")
	}
}
