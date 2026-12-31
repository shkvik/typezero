package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	pixels := shared.ReadInt()
	rows := 1

	for size := 1; size*size <= pixels; size++ {
		if pixels%size == 0 {
			rows = size
		}
	}

	fmt.Println(rows, pixels/rows)
}
