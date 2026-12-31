package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	lights := shared.ReadInts()
	turned := 0

	for index := 1; index+1 < len(lights); index++ {
		if lights[index-1] == 1 && lights[index] == 0 && lights[index+1] == 1 {
			lights[index+1] = 0
			turned++
		}
	}

	fmt.Println(turned)
}
