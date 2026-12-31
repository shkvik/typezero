package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rows, columns := shared.ReadPair()
	least, most := min(rows, columns), max(rows, columns)

	switch least {
	case 1:
		fmt.Println(most)
	case 2:
		fmt.Println(most/4*4 + min(most%4, 2)*2)
	default:
		fmt.Println((rows*columns + 1) / 2)
	}
}
