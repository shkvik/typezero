package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007
const half = (modulo + 1) / 2

func times(a, b int) int {
	return a % modulo * (b % modulo) % modulo
}

func main() {
	most := shared.ReadInt()
	sixth := shared.Power(6, modulo-2, modulo)
	last := most % modulo
	ones := times(times(last, last+1), half)
	squares := times(times(last, last+1), times(2*last+1, sixth))
	base := (times(last+1, ones) - squares + modulo) % modulo
	// Sums of the second, fourth and sixth powers of the coordinates up to each one, on both sides.
	sums := [][3]int{{}}
	y := 0

	for (y+1)*(y+1) <= most {
		before := sums[y]
		y++
		square := y * y % modulo
		fourth := square * square % modulo
		sums = append(sums, [3]int{
			(before[0] + 2*square) % modulo,
			(before[1] + 2*fourth) % modulo,
			(before[2] + 2*(fourth*square%modulo)) % modulo,
		})
	}

	total := 0

	for x := 0; x*x <= most; x++ {
		for x*x+y*y > most {
			y--
		}

		x2 := x * x % modulo
		x4 := x2 * x2 % modulo
		x6 := x4 * x2 % modulo
		count := 2*y + 1
		y2, y4, y6 := sums[y][0], sums[y][1], sums[y][2]
		first := (x2*count + y2) % modulo
		second := (x4*count + 2*(x2*y2%modulo) + y4) % modulo
		third := (x6*count + 3*(x4*y2%modulo) + 3*(x2*y4%modulo) + y6) % modulo
		lines := times(times(last+1, second-first+modulo), half)
		cubes := times(2*third+3*(modulo-second)+first, sixth)
		own := (base*count - lines + cubes + modulo) % modulo

		if x > 0 {
			own *= 2
		}

		total = (total + own) % modulo
	}

	fmt.Println(total)
}
