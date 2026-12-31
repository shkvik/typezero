package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	top, bottom := shared.ReadText(), shared.ReadText()
	before, count := 0, 0

	for index := range top {
		now := strings.Count(top[index:index+1]+bottom[index:index+1], "0")

		if before+now >= 3 {
			count++
			before = before + now - 3
		} else {
			before = now
		}
	}

	fmt.Println(count)
}
