package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func main() {
	var a, b, c, d int
	fmt.Scan(&a, &b, &c, &d)
	large, empty := max(a*d, b*c), shared.Abs(a*d-b*c)
	divisor := common(large, empty)
	fmt.Printf("%d/%d\n", empty/divisor, large/divisor)
}
