package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	rows, columns, product := shared.ReadTriple()

	if product == -1 && rows%2 != columns%2 {
		fmt.Println(0)

		return
	}

	fmt.Println(shared.Power(shared.Power(2, rows-1, modulo), columns-1, modulo))
}
