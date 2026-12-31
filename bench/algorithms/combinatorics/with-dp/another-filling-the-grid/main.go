package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size, most := shared.ReadPair()
	factorials := shared.NewFactorials(size, modulo)
	none := shared.Power(most-1, size, modulo)
	total := 0

	for bad := 0; bad <= size; bad++ {
		row := shared.Power(most, size-bad, modulo) * shared.Power(most-1, bad, modulo) % modulo
		good := shared.Power((row-none+modulo)%modulo, size, modulo)
		part := factorials.Choose(size, bad) * good % modulo

		if bad%2 == 1 {
			part = modulo - part
		}

		total += part
	}

	fmt.Println(total % modulo)
}
