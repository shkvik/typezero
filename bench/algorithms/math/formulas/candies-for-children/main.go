package main

import (
	"algorithms/shared"
	"fmt"
)

func byCount(size, last, candies int) int {
	for sweet := size; sweet >= 0; sweet-- {
		rest := (candies-1)%(size+sweet) + 1

		for extra := 0; extra <= 1; extra++ {
			inside := rest - last + extra
			outside := sweet - inside

			if inside >= extra && inside <= last && outside >= 0 && outside <= size-last {
				return sweet
			}
		}
	}

	return -1
}

func byCircles(size, last, candies int) int {
	best := -1

	for circles := 0; circles*size <= candies; circles++ {
		for extra := 0; extra <= 1; extra++ {
			left := candies - circles*size - last + extra

			if left < extra {
				continue
			}

			sweet := (left + size - last) / (circles + 1)

			if circles > 0 {
				sweet = min(sweet, (left-extra)/circles)
			}

			inside := left - circles*sweet

			if inside >= extra && inside <= last && sweet >= inside {
				best = max(best, sweet)
			}
		}
	}

	return best
}

func main() {
	numbers := shared.ReadInts()
	size, from, to, candies := numbers[0], numbers[1], numbers[2], numbers[3]
	last := (to-from+size)%size + 1

	if size <= 2_000_000 {
		fmt.Println(byCount(size, last, candies))
	} else {
		fmt.Println(byCircles(size, last, candies))
	}
}
