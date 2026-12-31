package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	rows, columns := shared.ReadPair()
	dots := strings.Repeat(".", columns-1)

	for row := range rows {
		switch row % 4 {
		case 1:
			fmt.Println(dots + "#")
		case 3:
			fmt.Println("#" + dots)
		default:
			fmt.Println(strings.Repeat("#", columns))
		}
	}
}
