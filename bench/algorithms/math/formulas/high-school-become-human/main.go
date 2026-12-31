package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	x, y := shared.ReadPair()

	if x == y || min(x, y) == 2 && max(x, y) == 4 {
		fmt.Println("=")

		return
	}

	first := float64(y) * math.Log(float64(x))
	second := float64(x) * math.Log(float64(y))

	if first < second {
		fmt.Println("<")
	} else {
		fmt.Println(">")
	}
}
