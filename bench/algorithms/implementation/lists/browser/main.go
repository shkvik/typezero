package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	tabs, cursor, left, right := numbers[0], numbers[1], numbers[2], numbers[3]
	toLeft, toRight := shared.Abs(cursor-left), shared.Abs(cursor-right)

	switch {
	case left == 1 && right == tabs:
		fmt.Println(0)
	case left == 1:
		fmt.Println(toRight + 1)
	case right == tabs:
		fmt.Println(toLeft + 1)
	default:
		fmt.Println(min(toLeft, toRight) + right - left + 2)
	}
}
