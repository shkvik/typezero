package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	squares := shared.ReadInt()
	tables := [][2]int{}

	for rows := 1; ; rows++ {
		own := rows * (rows + 1) * (2*rows + 1) / 6

		if own > squares {
			break
		}

		step := rows * (rows + 1) / 2

		if (squares-own)%step == 0 {
			tables = append(tables, [2]int{rows, rows + (squares-own)/step})
		}
	}

	for index := len(tables) - 1; index >= 0; index-- {
		rows, columns := tables[index][0], tables[index][1]

		if rows != columns {
			tables = append(tables, [2]int{columns, rows})
		}
	}

	fmt.Println(len(tables))

	for _, table := range tables {
		fmt.Println(table[0], table[1])
	}
}
