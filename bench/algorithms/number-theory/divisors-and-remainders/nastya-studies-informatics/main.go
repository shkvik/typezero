package main

import (
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func main() {
	var from, to, divisor, multiple int
	fmt.Scan(&from, &to, &divisor, &multiple)
	product := multiple / divisor

	if multiple%divisor != 0 {
		product = 0
	}

	pairs := 0

	for a := 1; a*a <= product; a++ {
		b := product / a

		if product%a != 0 || a*divisor < from || b*divisor > to || common(a, b) != 1 {
			continue
		}
		if a == b {
			pairs++
		} else {
			pairs += 2
		}
	}

	fmt.Println(pairs)
}
