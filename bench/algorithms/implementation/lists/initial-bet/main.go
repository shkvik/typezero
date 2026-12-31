package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	coins := shared.Sum(shared.ReadInts())

	if coins > 0 && coins%5 == 0 {
		fmt.Println(coins / 5)
	} else {
		fmt.Println(-1)
	}
}
