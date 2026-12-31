package main

import (
	"algorithms/shared"
	"fmt"
)

func isEnough(candies, portion int) bool {
	eaten := 0

	for left := candies; left > 0; left -= left / 10 {
		own := min(portion, left)
		eaten += own
		left -= own
	}

	return eaten >= candies-eaten
}

func main() {
	candies := shared.ReadInt()
	low, high := 0, candies

	for high-low > 1 {
		middle := low + (high-low)/2

		if isEnough(candies, middle) {
			high = middle
		} else {
			low = middle
		}
	}

	fmt.Println(high)
}
