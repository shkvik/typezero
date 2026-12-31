package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
)

const modulo = 998_244_353

func signed(value, index int) int {
	if index%2 == 0 {
		return value
	}

	return (modulo - value) % modulo
}

func main() {
	count := shared.ReadInt()
	size := 1

	for size < count+4 {
		size *= 2
	}

	factorials := shared.NewFactorials(size+4, modulo)
	inverses := []int{1}

	for index := 1; index <= size+4; index++ {
		inverses = append(inverses, inverses[index-1]*shared.Power(index, modulo-2, modulo)%modulo)
	}

	series := shared.NewSeries(2*size, modulo)
	slope, log := make([]int, size), make([]int, size)
	bend, share := make([]int, size), make([]int, size)

	for index := range size {
		slope[index] = modulo - inverses[index+2]
		log[index] = signed(factorials.Of(index)*inverses[index+1]%modulo, index)
		bend[index] = signed(factorials.Of(index+1)*inverses[index+2]%modulo, index+1)
		share[index] = signed(1, index)
	}

	first := series.Inverse(slope, size)
	grown := series.Power(log, -count-1, size)
	second := series.Product(series.Product(grown, series.Inverse(bend, size), size), share, size)
	scaled, signs := make([]int, count+1), make([]int, count+1)

	for place := range scaled {
		value := first[place+1] - second[place+1]

		if place == 0 {
			value--
		}

		scaled[count-place] = (value%modulo + modulo) % modulo * factorials.Of(place) % modulo
		signs[place] = signed(inverses[place], place)
	}

	moved := series.Product(scaled, signs, size)
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for place := range count {
		fmt.Fprint(out, moved[count-place]*inverses[place]%modulo*factorials.Of(count)%modulo, " ")
	}
}
