package main

import (
	"fmt"
)

const modulo = 100_000_000

func main() {
	var footmen, horsemen, mostFoot, mostHorse int
	fmt.Scan(&footmen, &horsemen, &mostFoot, &mostHorse)
	// The lines by the numbers of men and by who stands at the end.
	lastFoot, lastHorse := make([][]int, footmen+1), make([][]int, footmen+1)

	for foot := range lastFoot {
		lastFoot[foot], lastHorse[foot] = make([]int, horsemen+1), make([]int, horsemen+1)

		for horse := range horsemen + 1 {
			if foot+horse == 0 {
				lastFoot[0][0], lastHorse[0][0] = 1, 1
				continue
			}

			first, second := 0, 0

			for run := 1; run <= min(mostFoot, foot); run++ {
				first += lastHorse[foot-run][horse]
			}

			for run := 1; run <= min(mostHorse, horse); run++ {
				second += lastFoot[foot][horse-run]
			}

			lastFoot[foot][horse], lastHorse[foot][horse] = first%modulo, second%modulo
		}
	}

	fmt.Println((lastFoot[footmen][horsemen] + lastHorse[footmen][horsemen]) % modulo)
}
