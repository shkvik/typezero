package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	x, y, z := shared.ReadTriple()
	x1, y1, z1 := shared.ReadTriple()
	faces := shared.ReadInts()
	sum := 0

	for index, axis := range [][2]int{{y, y1}, {z, z1}, {x, x1}} {
		if axis[0] < 0 {
			sum += faces[2*index]
		}
		if axis[0] > axis[1] {
			sum += faces[2*index+1]
		}
	}

	fmt.Println(sum)
}
