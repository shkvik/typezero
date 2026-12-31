package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, length := shared.ReadPair()
	best := length

	for _, bucket := range shared.ReadInts() {
		if length%bucket == 0 {
			best = min(best, length/bucket)
		}
	}

	fmt.Println(best)
}
