package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// strings counts the strings where so many first letters are different and so many last ones too.
func strings(factorials *shared.Factorials, letters, length, distinct int) int {
	if distinct > letters {
		return 0
	}

	first := factorials.Arrange(letters, distinct)
	common := 2*distinct - length

	if common <= 0 {
		return first * first % modulo * shared.Power(letters, -common, modulo) % modulo
	}

	return first * factorials.Arrange(letters-common, distinct-common) % modulo
}

func main() {
	letters, wanted := shared.ReadPair()
	factorials := shared.NewFactorials(letters, modulo)
	total := 0

	for run := 1; run <= letters; run++ {
		length := wanted + run
		own := strings(factorials, letters, length, run) - strings(factorials, letters, length, run+1)
		total = (total + own + modulo) % modulo
	}

	fmt.Println(total)
}
