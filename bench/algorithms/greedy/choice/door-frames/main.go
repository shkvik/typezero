package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length := shared.ReadInt()
	tall := shared.ReadInt()
	wide := shared.ReadInt()
	var bars func(talls, wides int) int
	bars = func(talls, wides int) int {
		if talls == 0 && wides == 0 {
			return 0
		}

		best := 6

		for a := 0; a <= talls; a++ {
			for b := 0; b <= wides; b++ {
				if a+b > 0 && a*tall+b*wide <= length {
					best = min(best, 1+bars(talls-a, wides-b))
				}
			}
		}

		return best
	}

	fmt.Println(bars(4, 2))
}
