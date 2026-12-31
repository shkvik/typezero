package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	sides := shared.ReadInts()
	a, b, c, d := sides[0], sides[1], sides[2], sides[3]
	changes := make([]int, b+c+2)

	for first := a; first <= b; first++ {
		changes[first+b]++
		changes[first+c+1]--
	}

	ways, triangles := 0, 0

	for sum, change := range changes {
		ways += change
		triangles += ways * max(0, min(d, sum-1)-c+1)
	}

	fmt.Println(triangles)
}
