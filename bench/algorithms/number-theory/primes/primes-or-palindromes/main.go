package main

import (
	"algorithms/shared"
	"fmt"
)

const size = 1_300_000

func isPalindrome(value int) bool {
	backwards := 0

	for left := value; left > 0; left /= 10 {
		backwards = backwards*10 + left%10
	}

	return backwards == value
}

func main() {
	top, bottom := shared.ReadPair()
	isComposite := make([]bool, size)
	primes, palindromes, best := 0, 0, 0

	for value := 1; value < size; value++ {
		if value > 1 && !isComposite[value] {
			primes++

			for place := value * value; place < size; place += value {
				isComposite[place] = true
			}
		}
		if isPalindrome(value) {
			palindromes++
		}
		if primes*bottom <= top*palindromes {
			best = value
		}
	}

	fmt.Println(best)
}
