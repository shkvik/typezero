package main

import (
	"algorithms/shared"
	"fmt"
)

func isPrime(value int) bool {
	for factor := 2; factor*factor <= value; factor++ {
		if value%factor == 0 {
			return false
		}
	}

	return true
}

func main() {
	for range shared.ReadInt() {
		a, b := shared.ReadPair()

		if a-b == 1 && isPrime(a+b) {
			fmt.Println("YES")
		} else {
			fmt.Println("NO")
		}
	}
}
