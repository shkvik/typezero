package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	count, least, length := shared.ReadTriple()
	factorials := shared.NewFactorials(2*count+1, modulo)
	shares := make([]int, count+1)

	for exponent := range shares {
		whole := factorials.Choose(2*exponent, exponent) * (2*exponent + 1) % modulo
		shares[exponent] = shared.Power(whole, modulo-2, modulo) * shared.Power(2, exponent, modulo) % modulo
	}

	answer := 0

	for covering := least; covering <= count; covering++ {
		own := 0

		for more := 0; covering+more <= count; more++ {
			part := factorials.Choose(count-covering, more) * shares[covering+more] % modulo

			if more%2 == 1 {
				part = modulo - part
			}

			own += part
		}

		answer = (answer + own%modulo*factorials.Choose(count, covering)) % modulo
	}

	fmt.Println(answer * (length % modulo) % modulo)
}
