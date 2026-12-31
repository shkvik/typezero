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
	var x, y, from, to int
	fmt.Scan(&x, &y, &from, &to)
	step := x / common(x, y) * y
	fmt.Println(to/step - (from-1)/step)
}
