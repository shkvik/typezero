package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	last, degree := shared.ReadPair()
	size := degree + 2
	smallest := make([]int, size+1)
	powers := make([]int, size+1)
	powers[1] = 1

	for number := 2; number <= size; number++ {
		if smallest[number] != 0 {
			factor := smallest[number]
			powers[number] = powers[factor] * powers[number/factor] % modulo
			continue
		}

		powers[number] = shared.Power(number, degree, modulo)

		for multiple := number; multiple <= size; multiple += number {
			if smallest[multiple] == 0 {
				smallest[multiple] = number
			}
		}
	}

	sums := make([]int, size+1)

	for number := 1; number <= size; number++ {
		sums[number] = (sums[number-1] + powers[number]) % modulo
	}
	if last <= size {
		fmt.Println(sums[last])

		return
	}

	factorials := shared.NewFactorials(size, modulo)
	product := 1

	for number := 0; number <= size; number++ {
		product = product * (last - number) % modulo
	}

	answer := 0

	for index := 1; index <= size; index++ {
		under := factorials.Of(index) * factorials.Of(size-index) % modulo
		near := under * (last - index) % modulo
		share := sums[index] * shared.Power(near, modulo-2, modulo) % modulo

		if (size-index)%2 == 0 {
			answer += share
		} else {
			answer += modulo - share
		}
	}

	fmt.Println(answer % modulo * product % modulo)
}
