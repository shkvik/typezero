package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left := shared.ReadInt()
	sum, factor := left, 2

	for left > 1 {
		if factor*factor > left {
			sum++
			break
		}
		if left%factor == 0 {
			left /= factor
			sum += left
		} else {
			factor++
		}
	}

	fmt.Println(sum)
}
