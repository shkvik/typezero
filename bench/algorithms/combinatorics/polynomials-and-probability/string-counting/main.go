package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	length := shared.ReadInt()
	limits := shared.ReadInts()
	width := length/2 + 3
	cells := width * width
	// The strings by the two last letters (0 is any other one) and the counts of the letters 1 and 2.
	ways := make([][]int, 9)

	for state := range ways {
		ways[state] = make([]int, cells)
		counts := [3]int{}
		counts[state/3]++
		counts[state%3]++
		ways[state][counts[1]*width+counts[2]] = []int{1, 24, 576}[counts[0]]
	}

	for size := 3; size <= length; size++ {
		next := make([][]int, 9)

		for state := range next {
			middle, last := state/3, state%3
			shift := []int{0, width, 1}[last]
			row := make([]int, cells)

			for before := range 3 {
				factor := []int{24, 1, 1}[last]

				if before == last {
					factor--
				}

				source := ways[before*3+middle]

				if factor == 0 {
					continue
				}

				for x := 0; x < min(width, size+1); x++ {
					for y := 0; y < min(width, size+1-x); y++ {
						cell := x*width + y

						if count := source[cell]; count > 0 && cell+shift < cells {
							row[cell+shift] += count * factor
						}
					}
				}
			}

			for cell := range row {
				row[cell] %= modulo
			}

			next[state] = row
		}

		ways = next
	}

	// The sums over all the counts that are not less than the given ones.
	sums := make([]int, cells)
	above := func(x, y int) int {
		if x < width && y < width {
			return sums[x*width+y]
		}

		return 0
	}

	for x := width - 1; x >= 0; x-- {
		for y := width - 1; y >= 0; y-- {
			sum := above(x, y+1) + above(x+1, y) - above(x+1, y+1) + modulo

			for _, row := range ways {
				sum += row[x*width+y]
			}

			sums[x*width+y] = sum % modulo
		}
	}

	total := sums[0]

	for index, limit := range limits {
		total += modulo - above(limit+1, 0)

		for _, other := range limits[index+1:] {
			total += above(limit+1, other+1)
		}
	}

	fmt.Println(total % modulo)
}
