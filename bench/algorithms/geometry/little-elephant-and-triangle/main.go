package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// starts gives the starts of all the lines along one side that go so many equal steps, by the step.
func starts(size, step int) int {
	count := size / step

	return count*(size+1) - step*count*(count+1)/2
}

func main() {
	width, height := shared.ReadPair()
	// The points by the parity of both coordinates: the area of a triangle depends only on it.
	var classes [4]int

	for kind := range classes {
		classes[kind] = (width + 2 - kind/2) / 2 * ((height + 2 - kind%2) / 2) % modulo
	}

	total := 0

	for a, first := range classes {
		for b, second := range classes {
			for c, third := range classes {
				area := (b/2-a/2)*(c%2-a%2) - (c/2-a/2)*(b%2-a%2)

				if area%2 == 0 {
					total = (total + first*second%modulo*third) % modulo
				}
			}
		}
	}

	most, inside := max(width, height), 0
	totient := make([]int, most+1)

	for number := range totient {
		totient[number] = number
	}

	for step := 1; step <= most; step++ {
		for multiple := 2 * step; multiple <= most; multiple += step {
			totient[multiple] -= totient[step]
		}

		own := totient[step]

		if step == 1 {
			own = 0
		}

		wide, high := starts(width, step), starts(height, step)
		pairs := (2*(wide*high%modulo) + wide*(height+1) + high*(width+1)) % modulo
		inside = (inside + own*pairs) % modulo
	}

	// The triangles on one line are not counted.
	points := (width + 1) * (height + 1) % modulo
	same := 3*(points*(points-1)%modulo) + points
	fmt.Println(((total-same-6*inside)%modulo + modulo) % modulo)
}
