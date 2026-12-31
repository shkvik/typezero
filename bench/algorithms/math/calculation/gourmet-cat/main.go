package main

import (
	"algorithms/shared"
	"fmt"
)

// Fish, rabbit and chicken by their number.
var week = []int{0, 1, 2, 0, 2, 1, 0}

func daysFrom(start int, left [3]int) int {
	for days := 0; ; days++ {
		food := week[(start+days)%7]

		if left[food] == 0 {
			return days
		}

		left[food]--
	}
}

func main() {
	fish, rabbit, chicken := shared.ReadTriple()
	weeks := min(fish/3, rabbit/2, chicken/2)
	left := [3]int{fish - 3*weeks, rabbit - 2*weeks, chicken - 2*weeks}
	days := 0

	for start := range week {
		days = max(days, daysFrom(start, left))
	}

	fmt.Println(7*weeks + days)
}
