package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	factor, extra, seconds, start := numbers[0], numbers[1], numbers[2], numbers[3]
	bacteria, skipped := 1, 0

	for skipped < seconds && bacteria*factor+extra <= start {
		bacteria = bacteria*factor + extra
		skipped++
	}

	fmt.Println(seconds - skipped)
}
