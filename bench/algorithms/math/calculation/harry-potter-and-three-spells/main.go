package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	a, b, c, d, e, f := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4], numbers[5]
	hasLead := b > 0 && (a == 0 || b*d*f > a*c*e)

	if d > 0 && (c == 0 || hasLead) {
		fmt.Println("Ron")
	} else {
		fmt.Println("Hermione")
	}
}
