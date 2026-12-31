package main

import (
	"algorithms/shared"
	"fmt"
)

type mix struct{ cold, hot, extra int }

func (m mix) isBetter(other mix) bool {
	total, otherTotal := m.cold+m.hot, other.cold+other.hot
	difference := m.extra*otherTotal - other.extra*total

	return difference < 0 || difference == 0 && total > otherTotal
}

func best(t1, t2, x1, x2, t0 int) mix {
	below, above := t0-t1, t2-t0

	if above == 0 && below == 0 {
		return mix{x1, x2, 0}
	}
	if below == 0 {
		return mix{x1, 0, 0}
	}

	found := mix{0, x2, above * x2}

	for cold := 1; cold <= x1 && above > 0; cold++ {
		hot := (cold*below + above - 1) / above

		if hot > x2 {
			break
		}
		if own := (mix{cold, hot, above*hot - below*cold}); own.isBetter(found) {
			found = own
		}
	}

	return found
}

func main() {
	numbers := shared.ReadInts()
	own := best(numbers[0], numbers[1], numbers[2], numbers[3], numbers[4])
	fmt.Println(own.cold, own.hot)
}
