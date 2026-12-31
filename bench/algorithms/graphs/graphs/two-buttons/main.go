package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	start, number := shared.ReadPair()
	clicks := 0

	for number > start {
		if number%2 == 0 {
			number /= 2
		} else {
			number++
		}

		clicks++
	}

	fmt.Println(clicks + start - number)
}
