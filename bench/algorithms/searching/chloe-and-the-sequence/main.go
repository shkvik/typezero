package main

import (
	"algorithms/shared"
	"fmt"
)

func valueAt(place int) int {
	if place%2 == 1 {
		return 1
	}

	return 1 + valueAt(place/2)
}

func main() {
	_, place := shared.ReadPair()
	fmt.Println(valueAt(place))
}
