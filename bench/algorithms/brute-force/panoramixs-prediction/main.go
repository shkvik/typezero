package main

import (
	"algorithms/shared"
	"fmt"
)

func isPrime(value int) bool {
	for divisor := 2; divisor*divisor <= value; divisor++ {
		if value%divisor == 0 {
			return false
		}
	}

	return value > 1
}

func main() {
	first, second := shared.ReadPair()
	next := first + 1

	for !isPrime(next) {
		next++
	}
	if next == second {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
