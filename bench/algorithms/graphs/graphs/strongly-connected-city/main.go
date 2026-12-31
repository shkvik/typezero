package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadText()
	rows, columns := shared.ReadText(), shared.ReadText()
	border := string([]byte{rows[0], columns[len(columns)-1], rows[len(rows)-1], columns[0]})

	if border == ">v<^" || border == "<^>v" {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
