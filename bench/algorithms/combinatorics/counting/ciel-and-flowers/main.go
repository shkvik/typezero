package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	red, green, blue := shared.ReadTriple()
	best := 0

	for mixed := 0; mixed <= min(2, red, green, blue); mixed++ {
		best = max(best, mixed+(red-mixed)/3+(green-mixed)/3+(blue-mixed)/3)
	}

	fmt.Println(best)
}
