package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	length, limit := shared.ReadPair()
	size := 1

	for size <= length+1 {
		size *= 2
	}

	under := []int{1, (modulo - (limit+1)/2%modulo) % modulo}

	for degree := 0; degree+2 <= length; degree++ {
		all := (limit + degree) / 2
		top := (all + 1) % modulo * ((all-degree)%modulo + modulo) % modulo
		ratio := top * shared.Power((degree+1)*(degree+2), modulo-2, modulo) % modulo
		under = append(under, (modulo-under[degree])*ratio%modulo)
	}

	over := make([]int, len(under))

	for degree, value := range under {
		over[degree] = (modulo - value) * degree % modulo
	}

	series := shared.NewSeries(2*size, modulo)
	fmt.Println(series.Product(over, series.Inverse(under, size), size)[length])
}
