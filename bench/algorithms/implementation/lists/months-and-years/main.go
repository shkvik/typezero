package main

import (
	"algorithms/shared"
	"fmt"
)

var year = []int{31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}

func isSame(wanted []int, start, leap int) bool {
	for index, days := range wanted {
		month := start + index
		own := year[month%12]

		if month/12 == leap && month%12 == 1 {
			own++
		}
		if own != days {
			return false
		}
	}

	return true
}

func main() {
	shared.ReadInt()
	wanted := shared.ReadInts()
	isPossible := false

	for start := range 12 {
		for leap := range 5 {
			isPossible = isPossible || isSame(wanted, start, leap)
		}
	}
	if isPossible {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
