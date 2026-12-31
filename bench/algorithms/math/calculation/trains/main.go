package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b := shared.ReadPair()
	toDasha, toMasha := 0, 0
	time := 0

	for first, second := a, b; ; {
		next := min(first, second)

		if first < second || first == second && a > b {
			toDasha += next - time
		} else {
			toMasha += next - time
		}
		if first == second {
			break
		}

		time = next

		if first == next {
			first += a
		} else {
			second += b
		}
	}

	switch {
	case toDasha == toMasha:
		fmt.Println("Equal")
	case toDasha > toMasha:
		fmt.Println("Dasha")
	default:
		fmt.Println("Masha")
	}
}
