package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left, step := shared.ReadPair()
	days := 0

	for left > 0 {
		days++
		left--

		if days%step == 0 {
			left++
		}
	}

	fmt.Println(days)
}
