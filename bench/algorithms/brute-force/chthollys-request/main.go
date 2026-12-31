package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count, modulo := shared.ReadPair()
	sum := 0

	for half := 1; half <= count; half++ {
		value := half

		for left := half; left > 0; left /= 10 {
			value = value*10 + left%10
		}

		sum += value
	}

	fmt.Println(sum % modulo)
}
