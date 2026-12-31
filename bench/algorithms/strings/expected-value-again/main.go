package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	length, letters := shared.ReadPair()
	signs := make([]int, 2*length+1)
	divisors := make([][]int, 2*length+1)
	signs[1] = 1

	for divisor := 1; divisor <= 2*length; divisor++ {
		sign := signs[divisor]

		if sign == 0 {
			continue
		}

		for number := divisor; number <= 2*length; number += divisor {
			divisors[number] = append(divisors[number], divisor)

			if number > divisor {
				signs[number] -= sign
			}
		}
	}

	powers := []int{1}

	for index := range length {
		powers = append(powers, powers[index]*letters%modulo)
	}

	total := 0

	for common := 1; common < length; common++ {
		most := (length - 1) / common

		for sum := 2; sum <= 2*most; sum++ {
			from, to := max(1, sum-most), min(most, sum-1)
			pairs := 0

			for _, divisor := range divisors[sum] {
				pairs += signs[divisor] * (to/divisor - (from-1)/divisor)
			}

			total = (total + pairs*powers[max(common, sum*common-length)]) % modulo
		}
	}

	fmt.Println(total * shared.Power(powers[length], modulo-2, modulo) % modulo)
}
