package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_009

func main() {
	length, digits := shared.ReadPair()

	if digits < 20 && length >= 1<<digits {
		fmt.Println(0)

		return
	}

	all := shared.Power(2, digits, modulo)
	ways := 1

	for index := 1; index <= length; index++ {
		ways = ways * ((all - index + modulo) % modulo) % modulo
	}

	fmt.Println(ways)
}
