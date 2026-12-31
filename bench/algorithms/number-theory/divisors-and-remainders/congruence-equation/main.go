package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	value, modulo, most := numbers[1], numbers[2], numbers[3]
	inverse := shared.Power(numbers[0], modulo-2, modulo)
	period := modulo * (modulo - 1)
	count := 0

	for index := 1; index < modulo; index++ {
		value = value * inverse % modulo
		first := index + (modulo-1)*((index-value+modulo)%modulo)

		if first <= most {
			count += (most-first)/period + 1
		}
	}

	fmt.Println(count)
}
