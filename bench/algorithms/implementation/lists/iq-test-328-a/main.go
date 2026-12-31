package main

import (
	"algorithms/shared"
	"fmt"
)

func next(a, b, c, d int) int {
	if b-a == c-b && c-b == d-c {
		return 2*d - c
	}
	if b*b == a*c && c*c == b*d && d*d%c == 0 {
		return d * d / c
	}

	return 42
}

func main() {
	numbers := shared.ReadInts()
	fmt.Println(next(numbers[0], numbers[1], numbers[2], numbers[3]))
}
