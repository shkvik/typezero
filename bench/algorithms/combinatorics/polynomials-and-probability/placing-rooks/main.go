package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	size, pairs := shared.ReadPair()
	factorials := shared.NewFactorials(size, modulo)

	if pairs >= size {
		fmt.Println(0)

		return
	}
	if pairs == 0 {
		fmt.Println(factorials.Of(size))

		return
	}

	rows := size - pairs
	onto := 0

	for free := range rows {
		ways := factorials.Choose(rows, free) * shared.Power(rows-free, size, modulo) % modulo

		if free%2 == 1 {
			ways = modulo - ways
		}

		onto = (onto + ways) % modulo
	}

	fmt.Println(2 * factorials.Choose(size, rows) % modulo * onto % modulo)
}
