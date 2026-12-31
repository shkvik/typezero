package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	length, notes := shared.ReadPair()
	factorials := shared.NewFactorials(length, modulo)
	sums := []int{0, 1}
	songs := 1

	for signs := 1; signs < length; signs++ {
		parts := (sums[signs] - sums[max(0, signs-notes+1)] + modulo) % modulo
		sums = append(sums, (sums[signs]+parts)%modulo)
		songs += 2 * (factorials.Choose(length-1, signs) * parts % modulo)
	}

	fmt.Println(songs % modulo)
}
