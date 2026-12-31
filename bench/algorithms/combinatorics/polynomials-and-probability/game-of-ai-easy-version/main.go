package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, modulo := shared.ReadPair()
	factorials := shared.NewFactorials(size, modulo)
	inverses, longPowers := []int{1}, []int{1}

	for index := 1; index <= size; index++ {
		inverses = append(inverses, inverses[index-1]*shared.Power(index, modulo-2, modulo)%modulo)
		longPowers = append(longPowers, longPowers[index-1]*(size-1)%modulo)
	}

	total := 0

	for paths := 1; paths < size; paths++ {
		alone := 1

		for single := range paths {
			long, rest := paths-single, size-single

			if rest >= 2*long {
				orders := inverses[single] * inverses[long] % modulo
				cuts := factorials.Choose(rest-long-1, long-1)
				goals := alone * longPowers[long] % modulo
				total = (total + orders*cuts%modulo*goals) % modulo
			}

			alone = alone * (size - paths) % modulo
		}
	}

	fmt.Println(total * factorials.Of(size) % modulo)
}
