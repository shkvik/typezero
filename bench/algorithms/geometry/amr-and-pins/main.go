package main

import (
	"fmt"
)

func main() {
	var radius, x1, y1, x2, y2 int
	fmt.Scan(&radius, &x1, &y1, &x2, &y2)
	squared := (x1-x2)*(x1-x2) + (y1-y2)*(y1-y2)
	steps := 0

	for 4*radius*radius*steps*steps < squared {
		steps++
	}

	fmt.Println(steps)
}
