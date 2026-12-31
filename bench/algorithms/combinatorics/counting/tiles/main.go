package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	width, height := shared.ReadPair()
	fmt.Println(shared.Power(2, width+height, 998_244_353))
}
