package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	length, degree := shared.ReadPair()
	factorials := shared.NewFactorials(degree, modulo)
	size := 1

	for size <= degree {
		size *= 2
	}

	signs, powers := make([]int, degree+1), make([]int, degree+1)

	for index := range degree + 1 {
		share := shared.Power(factorials.Of(index), modulo-2, modulo)
		powers[index] = shared.Power(index, degree, modulo) * share % modulo

		if index%2 == 1 {
			share = modulo - share
		}

		signs[index] = share
	}

	parts := shared.NewSeries(2*size, modulo).Product(signs, powers, size)
	falling, total := 1, 0

	for count := 1; count <= min(degree, length); count++ {
		falling = falling * ((length - count + 1) % modulo) % modulo
		total = (total + parts[count]*falling%modulo*shared.Power(length+1, length-count, modulo)) % modulo
	}

	fmt.Println(total)
}
