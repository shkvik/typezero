package main

import (
	"algorithms/shared"
	"fmt"
)

func divisor(a, b int) int {
	if b == 0 {
		return a
	}

	return divisor(b, a%b)
}

func main() {
	first, second := shared.ReadPair()
	difference := shared.Abs(first - second)
	least, answer := first/divisor(first, second)*second, 0

	for factor := 1; factor*factor <= difference; factor++ {
		if difference%factor != 0 {
			continue
		}

		for _, common := range []int{factor, difference / factor} {
			shift := (common - first%common) % common
			one, other := first+shift, second+shift
			multiple := one / divisor(one, other) * other

			if multiple < least || multiple == least && shift < answer {
				least, answer = multiple, shift
			}
		}
	}

	fmt.Println(answer)
}
