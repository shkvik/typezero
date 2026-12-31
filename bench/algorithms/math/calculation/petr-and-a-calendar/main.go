package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	days := []int{31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
	month, weekday := shared.ReadPair()
	fmt.Println((days[month-1] + weekday - 1 + 6) / 7)
}
