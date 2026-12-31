package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, modulo := shared.ReadPair()
	factorials := []int{1}

	for factor := 1; factor <= size; factor++ {
		factorials = append(factorials, factorials[factor-1]*factor%modulo)
	}

	answer := 0

	for length := 1; length <= size; length++ {
		places := size - length + 1
		answer = (answer + factorials[length]*places%modulo*factorials[places]) % modulo
	}

	fmt.Println(answer)
}
