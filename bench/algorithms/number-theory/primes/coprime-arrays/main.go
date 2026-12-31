package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	length, most := shared.ReadPair()
	powers, mobius := make([]int, most+1), make([]int, most+1)
	isComposite := make([]bool, most+1)
	primes := []int{}
	powers[1], mobius[1] = 1, 1

	for value := 2; value <= most; value++ {
		if !isComposite[value] {
			primes = append(primes, value)
			mobius[value] = -1
			powers[value] = shared.Power(value, length, modulo)
		}

		for _, prime := range primes {
			next := value * prime

			if next > most {
				break
			}

			isComposite[next] = true
			powers[next] = powers[value] * powers[prime] % modulo

			if value%prime == 0 {
				break
			}

			mobius[next] = -mobius[value]
		}
	}

	changes := make([]int, most+1)

	for divisor, sign := range mobius {
		if sign == 0 {
			continue
		}

		for times := 1; times*divisor <= most; times++ {
			changes[times*divisor] += sign * (powers[times] - powers[times-1])
		}
	}

	count, total := 0, 0

	for bound := 1; bound <= most; bound++ {
		count = ((count+changes[bound])%modulo + modulo) % modulo
		total = (total + (count ^ bound)) % modulo
	}

	fmt.Println(total)
}
