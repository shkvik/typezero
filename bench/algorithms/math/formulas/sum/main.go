package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	one, other := shared.ReadPair()
	base := 2

	for _, digit := range fmt.Sprint(one, other) {
		base = max(base, int(digit-'0')+1)
	}

	length, carry := 0, 0

	for one > 0 || other > 0 || carry > 0 {
		sum := one%10 + other%10 + carry
		carry = 0

		if sum >= base {
			carry = 1
		}

		one /= 10
		other /= 10
		length++
	}

	fmt.Println(length)
}
