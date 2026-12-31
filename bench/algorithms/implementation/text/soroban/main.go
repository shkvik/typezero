package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	number := shared.ReadInt()

	for {
		digit := number % 10
		five := "O-"

		if digit >= 5 {
			five = "-O"
		}

		fmt.Printf("%s|%s-%s\n", five, strings.Repeat("O", digit%5), strings.Repeat("O", 4-digit%5))
		number /= 10

		if number == 0 {
			break
		}
	}
}
