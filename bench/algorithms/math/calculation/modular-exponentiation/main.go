package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	exponent := shared.ReadInt()
	number := shared.ReadInt()

	if exponent <= 30 {
		number &= 1<<exponent - 1
	}

	fmt.Println(number)
}
