package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 51_123_987

func newLayer(most, size int) [][][]int {
	layer := make([][][]int, most+2)

	for b := range layer {
		layer[b] = make([][]int, most+2)

		for c := range layer[b] {
			layer[b][c] = make([]int, size+1)
		}
	}

	return layer
}

func main() {
	size := shared.ReadInt()
	letters := shared.ReadText()
	most := (size + 2) / 3
	// The nearest place of each letter from every place on.
	var next [3][]int

	for index := range next {
		next[index] = make([]int, size+1)
		next[index][size] = size

		for place := size - 1; place >= 0; place-- {
			next[index][place] = next[index][place+1]

			if int(letters[place]-'a') == index {
				next[index][place] = place
			}
		}
	}

	total := 0
	// The ways to use so many letters a (the layer), b and c and to stand on a place.
	layer := newLayer(most, size)
	layer[0][0][0] = 1

	for a := range most + 1 {
		after := newLayer(most, size)

		for b := range most + 1 {
			for c := range most + 1 {
				isEven := a+b+c == size && max(a, b, c)-min(a, b, c) <= 1

				for place := range size {
					ways := layer[b][c][place] % modulo

					if ways == 0 {
						continue
					}
					if isEven {
						total = (total + ways) % modulo
					}

					after[b][c][next[0][place]] += ways
					layer[b+1][c][next[1][place]] += ways
					layer[b][c+1][next[2][place]] += ways
				}
			}
		}

		layer = after
	}

	fmt.Println(total)
}
