package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	from := max(numbers[0], numbers[2])
	to := min(numbers[1], numbers[3])
	time := to - from + 1

	if from <= numbers[4] && numbers[4] <= to {
		time--
	}

	fmt.Println(max(0, time))
}
