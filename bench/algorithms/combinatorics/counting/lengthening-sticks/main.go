package main

import (
	"fmt"
)

// broken counts the ways where the first stick is not shorter than the two others together.
func broken(large, others, extra int) int {
	ways := 0

	for added := 0; added <= extra; added++ {
		if rest := min(large+added-others, extra-added); rest >= 0 {
			ways += (rest + 1) * (rest + 2) / 2
		}
	}

	return ways
}

func main() {
	var a, b, c, extra int
	fmt.Scan(&a, &b, &c, &extra)
	all := (extra + 1) * (extra + 2) / 2 * (extra + 3) / 3
	fmt.Println(all - broken(a, b+c, extra) - broken(b, a+c, extra) - broken(c, a+b, extra))
}
