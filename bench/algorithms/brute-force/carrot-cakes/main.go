package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	cakes, time, batch, build := numbers[0], numbers[1], numbers[2], numbers[3]
	batches := (cakes + batch - 1) / batch

	if (batches-1)*time > build {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
