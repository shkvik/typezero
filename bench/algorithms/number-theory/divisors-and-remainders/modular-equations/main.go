package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b := shared.ReadPair()

	if a == b {
		fmt.Println("infinity")

		return
	}

	gap := a - b
	count := 0

	for divisor := 1; divisor*divisor <= gap; divisor++ {
		if gap%divisor != 0 {
			continue
		}
		if divisor > b {
			count++
		}
		if other := gap / divisor; other > b && other != divisor {
			count++
		}
	}

	fmt.Println(count)
}
