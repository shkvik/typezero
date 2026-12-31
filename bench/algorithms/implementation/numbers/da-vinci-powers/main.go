package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	exponent := shared.ReadInt()
	value := 1

	for index := 1; index <= exponent; index++ {
		value *= 2

		if index == 13 {
			value = 8092
		}
	}

	fmt.Println(value)
}
