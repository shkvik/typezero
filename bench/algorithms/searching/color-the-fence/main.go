package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	left := shared.ReadInt()
	prices := shared.ReadInts()
	least := slices.Min(prices)
	digits := []byte{}

	for length := left / least; length > 0; length-- {
		digit := 8

		for left-prices[digit] < (length-1)*least {
			digit--
		}

		digits = append(digits, byte('1'+digit))
		left -= prices[digit]
	}
	if len(digits) == 0 {
		fmt.Println("-1")
	} else {
		fmt.Println(string(digits))
	}
}
