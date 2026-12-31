package main

import (
	"fmt"
)

func main() {
	var ax, ay, bx, by, cx, cy int
	fmt.Scan(&ax, &ay, &bx, &by, &cx, &cy)
	squared := func(x, y int) int { return x*x + y*y }
	isLine := (bx-ax)*(cy-by) == (by-ay)*(cx-bx)

	if squared(ax-bx, ay-by) == squared(bx-cx, by-cy) && !isLine {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
