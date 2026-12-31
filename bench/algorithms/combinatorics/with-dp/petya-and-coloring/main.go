package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	rows, columns, colors := shared.ReadTriple()

	if columns == 1 {
		fmt.Println(shared.Power(colors, rows, modulo))

		return
	}

	factorials := shared.NewFactorials(max(rows, colors), modulo)
	most := min(rows, colors)
	middles := make([]int, most+1)

	for count := range middles {
		middles[count] = shared.Power(count, rows*(columns-2), modulo)
	}

	total := 0

	for count := 1; count <= most; count++ {
		onto := 0

		for used := 0; used <= count; used++ {
			part := factorials.Choose(count, used) * shared.Power(used, rows, modulo) % modulo

			if (count-used)%2 == 1 {
				part = modulo - part
			}

			onto = (onto + part) % modulo
		}

		pairs := 0

		for same := 0; same <= count; same++ {
			ways := factorials.Choose(count, same) * factorials.Choose(colors-count, count-same) % modulo
			pairs = (pairs + ways*middles[same]) % modulo
		}

		sides := onto * onto % modulo * pairs % modulo
		total = (total + sides*factorials.Choose(colors, count)) % modulo
	}

	fmt.Println(total)
}
