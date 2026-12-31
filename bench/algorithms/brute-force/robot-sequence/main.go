package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadText()
	commands := shared.ReadText()

	returns := 0

	for from := range commands {
		x, y := 0, 0

		for _, command := range commands[from:] {
			switch command {
			case 'R':
				x++
			case 'L':
				x--
			case 'U':
				y++
			case 'D':
				y--
			}
			if x == 0 && y == 0 {
				returns++
			}
		}
	}

	fmt.Println(returns)
}
