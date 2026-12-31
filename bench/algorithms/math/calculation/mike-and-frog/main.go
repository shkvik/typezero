package main

import (
	"algorithms/shared"
	"fmt"
)

type plant struct{ first, cycle int }

func reach(from, to, times, more, modulo int) int {
	height := from

	for time := 1; time <= modulo; time++ {
		height = (height*times + more) % modulo

		if height == to {
			return time
		}
	}

	return 0
}

func readPlant(modulo int) plant {
	from, to := shared.ReadPair()
	times, more := shared.ReadPair()

	return plant{reach(from, to, times, more, modulo), reach(to, to, times, more, modulo)}
}

func meet(xaniar, abol plant, modulo int) int {
	if xaniar.first == 0 || abol.first == 0 {
		return -1
	}

	for round := 0; round <= 2*modulo; round++ {
		time := xaniar.first + round*xaniar.cycle
		later := time - abol.first

		if later == 0 || later > 0 && abol.cycle > 0 && later%abol.cycle == 0 {
			return time
		}
		if xaniar.cycle == 0 {
			break
		}
	}

	return -1
}

func main() {
	modulo := shared.ReadInt()
	xaniar, abol := readPlant(modulo), readPlant(modulo)
	fmt.Println(meet(xaniar, abol, modulo))
}
