package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func main() {
	money, number, price := shared.ReadTriple()
	left, length := money/price, 0

	for {
		digits := len(strconv.Itoa(number))
		next := 1

		for range digits {
			next *= 10
		}

		count := min(next-number, left/digits)
		length += count
		left -= count * digits

		if number+count < next {
			break
		}

		number = next
	}

	fmt.Println(length)
}
