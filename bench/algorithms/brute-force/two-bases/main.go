package main

import (
	"algorithms/shared"
	"fmt"
)

func readNumber() int {
	_, base := shared.ReadPair()
	value := 0

	for _, digit := range shared.ReadInts() {
		value = value*base + digit
	}

	return value
}

func main() {
	x, y := readNumber(), readNumber()

	switch {
	case x < y:
		fmt.Println("<")
	case x > y:
		fmt.Println(">")
	default:
		fmt.Println("=")
	}
}
