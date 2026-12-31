package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	walruses, left := shared.ReadPair()

	for place := 1; left >= place; place = place%walruses + 1 {
		left -= place
	}

	fmt.Println(left)
}
