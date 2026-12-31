package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	number := shared.ReadInt()
	count := number / 2
	primes := slices.Repeat([]string{"2"}, count)

	if number%2 == 1 {
		primes[count-1] = "3"
	}

	fmt.Println(count)
	fmt.Println(strings.Join(primes, " "))
}
