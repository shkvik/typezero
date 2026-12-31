package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	count, width, first, last := numbers[0], numbers[1], numbers[2], numbers[3]
	rows := (last-1)/width - (first-1)/width
	left, right := (first-1)%width, (last-1)%width

	if last == count {
		right = width - 1
	}

	starts, ends := left == 0, right == width-1

	switch {
	case rows == 0 || starts && ends:
		fmt.Println(1)
	case starts || ends || rows == 1 || left == right+1:
		fmt.Println(2)
	default:
		fmt.Println(3)
	}
}
