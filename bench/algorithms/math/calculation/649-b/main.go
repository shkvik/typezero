package main

import (
	"algorithms/shared"
	"fmt"
)

func climb(count int) int {
	return min(5*count, count+10)
}

func main() {
	porches, floors, flats := shared.ReadTriple()
	from, to := shared.ReadPair()
	first := (from - 1) / (floors * flats)
	second := (to - 1) / (floors * flats)
	low := (from - 1) / flats % floors
	high := (to - 1) / flats % floors

	if first == second {
		fmt.Println(climb(shared.Abs(low - high)))
	} else {
		gap := shared.Abs(first - second)
		fmt.Println(climb(low) + 15*min(gap, porches-gap) + climb(high))
	}
}
