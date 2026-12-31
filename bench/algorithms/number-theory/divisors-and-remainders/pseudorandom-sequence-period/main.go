package main

import (
	"fmt"
)

func main() {
	var a, b, modulo, value int
	fmt.Scan(&a, &b, &modulo, &value)
	places := map[int]int{}

	for step := 0; ; step++ {
		if first, isKnown := places[value]; isKnown {
			fmt.Println(step - first)

			return
		}

		places[value] = step
		value = (a*value + b) % modulo
	}
}
