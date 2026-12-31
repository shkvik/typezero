package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	rows, columns := shared.ReadPair()
	a, b := shared.ReadPair()
	days := shared.ReadInt()
	chance := a * shared.Power(b, modulo-2, modulo) % modulo
	rest := (1 - chance + modulo) % modulo
	factorials := shared.NewFactorials(days, modulo)
	// The chances to lose so many squares from one side, and their sums.
	lost, sums := make([]int, columns), make([]int, columns+1)

	for count := range lost {
		if count <= days {
			hit := factorials.Choose(days, count) * shared.Power(chance, count, modulo) % modulo
			lost[count] = hit * shared.Power(rest, days-count, modulo) % modulo
		}

		sums[count+1] = (sums[count] + lost[count]) % modulo
	}

	// The chances that the last row ends not later than each column.
	before := make([]int, columns+1)
	before[columns] = 1

	for range rows {
		now := make([]int, columns+1)
		cut := 0

		for right := 1; right <= columns; right++ {
			cut = (cut + lost[right-1]*before[right-1]) % modulo
			near := (before[columns] - before[columns-right] + modulo) % modulo
			inside := (near*sums[right] - cut + modulo) % modulo
			now[right] = (now[right-1] + lost[columns-right]*inside) % modulo
		}

		before = now
	}

	fmt.Println(before[columns])
}
