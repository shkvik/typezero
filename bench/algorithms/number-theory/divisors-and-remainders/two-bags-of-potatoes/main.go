package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	second, divisor, most := shared.ReadTriple()
	first := divisor - second%divisor

	if first+second > most {
		fmt.Println(-1)

		return
	}

	for ; first+second <= most; first += divisor {
		fmt.Print(first, " ")
	}
}
