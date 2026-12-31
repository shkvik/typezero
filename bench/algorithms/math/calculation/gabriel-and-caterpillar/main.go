package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	start, apple := shared.ReadPair()
	up, down := shared.ReadPair()
	left := apple - start - 8*up

	if left <= 0 {
		fmt.Println(0)
	} else if up <= down {
		fmt.Println(-1)
	} else {
		day := 12 * (up - down)
		fmt.Println((left + day - 1) / day)
	}
}
