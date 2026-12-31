package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	days := shared.ReadInts()
	last := days[len(days)-1]
	step := days[1] - days[0]

	for index := 1; index < len(days); index++ {
		if days[index]-days[index-1] != step {
			fmt.Println(last)

			return
		}
	}

	fmt.Println(last + step)
}
