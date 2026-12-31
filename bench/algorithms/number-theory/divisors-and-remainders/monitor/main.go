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
	var a, b, x, y int
	fmt.Scan(&a, &b, &x, &y)
	width, height := x/common(x, y), y/common(x, y)
	times := min(a/width, b/height)
	fmt.Println(times*width, times*height)
}
