package main

import (
	"fmt"
)

func main() {
	var most, a, b, c, d int
	fmt.Scan(&most, &a, &b, &c, &d)
	isFine := func(value int) bool { return value >= 1 && value <= most }
	corners := 0

	for corner := 1; corner <= most; corner++ {
		if isFine(corner+b-c) && isFine(corner+a-d) && isFine(corner+a+b-c-d) {
			corners++
		}
	}

	fmt.Println(corners * most)
}
