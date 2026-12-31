package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	pages, speed, most, faster, again := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]
	read, days := speed, 1

	for read < pages {
		speed = min(most, speed+faster)
		read += speed - again
		days++
	}

	fmt.Println(days)
}
