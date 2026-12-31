package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func isEnough(plates, table, plate int) bool {
	if plates <= 2 {
		return plates*plate <= table
	}

	half := float64(table-plate) * math.Sin(math.Pi/float64(plates))

	return plate <= table && half+1e-8 >= float64(plate)
}

func main() {
	if isEnough(shared.ReadTriple()) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
