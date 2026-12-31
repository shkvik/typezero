package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	place := shared.ReadText()
	columns, rows := 3, 3

	if place[0] == 'a' || place[0] == 'h' {
		columns = 2
	}
	if place[1] == '1' || place[1] == '8' {
		rows = 2
	}

	fmt.Println(columns*rows - 1)
}
