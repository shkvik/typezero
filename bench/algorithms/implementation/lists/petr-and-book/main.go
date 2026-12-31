package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left := shared.ReadInt()
	pages := shared.ReadInts()
	day := 0

	for left > pages[day%7] {
		left -= pages[day%7]
		day++
	}

	fmt.Println(day%7 + 1)
}
