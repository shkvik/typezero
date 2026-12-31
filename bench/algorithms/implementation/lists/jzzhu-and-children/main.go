package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, gift := shared.ReadPair()
	last, most := 0, 0

	for index, wish := range shared.ReadInts() {
		rounds := (wish + gift - 1) / gift

		if rounds >= most {
			most = rounds
			last = index + 1
		}
	}

	fmt.Println(last)
}
