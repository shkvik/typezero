package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	duration, ready, rate := shared.ReadTriple()
	starts := 0

	for ready < duration {
		ready *= rate
		starts++
	}

	fmt.Println(starts)
}
