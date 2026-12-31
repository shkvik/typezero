package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length, letter, copy := shared.ReadTriple()
	best := []int{0, letter}

	for size := 2; size <= length; size++ {
		best = append(best, min(best[size-1]+letter, best[(size+1)/2]+copy+size%2*letter))
	}

	fmt.Println(best[length])
}
