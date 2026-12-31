package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	first, second, x, y := numbers[0], numbers[1], numbers[2], numbers[3]
	low, high := 0, 4_000_000_000

	for high-low > 1 {
		middle := (low + high) / 2
		isOwn := middle-middle/x >= first && middle-middle/y >= second

		if isOwn && middle-middle/(x*y) >= first+second {
			high = middle
		} else {
			low = middle
		}
	}

	fmt.Println(high)
}
