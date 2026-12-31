package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func main() {
	place := shared.ReadInt() - 1
	digits, first := 1, 1

	for place >= first*9*digits {
		place -= first * 9 * digits
		first *= 10
		digits++
	}

	number := strconv.Itoa(first + place/digits)
	fmt.Println(number[place%digits : place%digits+1])
}
