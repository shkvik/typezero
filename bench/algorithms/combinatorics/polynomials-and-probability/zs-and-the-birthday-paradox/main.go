package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_003

func main() {
	exponent, people := shared.ReadPair()

	if exponent < 62 && people > 1<<exponent {
		fmt.Println(1, 1)

		return
	}

	twos := 0

	for rest := (people - 1) / 2; rest > 0; rest /= 2 {
		twos += rest
	}

	days := shared.Power(2, exponent, modulo)
	share := shared.Power(shared.Power(2, modulo-2, modulo), twos, modulo)
	under := shared.Power(days, people-1, modulo) * share % modulo
	different := 0

	if people-1 < modulo {
		different = share

		for index := 1; index < people; index++ {
			different = different * ((days - index + 2*modulo) % modulo) % modulo
		}
	}

	fmt.Println((under-different+modulo)%modulo, under)
}
