package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func expected(prime, count, steps int) int {
	values, shares := []int{1}, []int{1}

	for index := range count {
		values = append(values, values[index]*(prime%modulo)%modulo)
		shares = append(shares, shared.Power(index+2, modulo-2, modulo))
	}

	for range steps {
		sum := 0

		for index, value := range values {
			sum = (sum + value) % modulo
			values[index] = sum * shares[index] % modulo
		}
	}

	return values[count]
}

func main() {
	rest, steps := shared.ReadPair()
	answer := 1

	for factor := 2; factor*factor <= rest; factor++ {
		count := 0

		for rest%factor == 0 {
			rest /= factor
			count++
		}
		if count > 0 {
			answer = answer * expected(factor, count, steps) % modulo
		}
	}
	if rest > 1 {
		answer = answer * expected(rest, 1, steps) % modulo
	}

	fmt.Println(answer)
}
