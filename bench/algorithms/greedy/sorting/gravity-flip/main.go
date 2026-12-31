package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	columns := shared.ReadInts()
	slices.Sort(columns)

	for _, column := range columns {
		fmt.Print(column, " ")
	}
}
