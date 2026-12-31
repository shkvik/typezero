package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const modulo = 10007

func product(one, other []int) []int {
	result := make([]int, len(one)+len(other)-1)

	for i, a := range one {
		if a == 0 {
			continue
		}

		for j, b := range other {
			result[i+j] = (result[i+j] + a*b) % modulo
		}
	}

	return result
}

func powersOf(loops, most int) [][]int {
	list := [][]int{{1}}

	for step := range most {
		list = append(list, product(list[step], []int{1, modulo - loops}))
	}

	return list
}

func half(series []int, from int) []int {
	result := []int{}

	for index := from; index < len(series); index += 2 {
		result = append(result, series[index])
	}

	return result
}

func coefficient(top, bottom []int, place int) int {
	for rest := place; rest > 0; rest /= 2 {
		turned := slices.Clone(bottom)

		for index := 1; index < len(turned); index += 2 {
			turned[index] = (modulo - turned[index]) % modulo
		}

		top = half(product(top, turned), rest%2)
		bottom = half(product(bottom, turned), 0)
	}

	return shared.At(top, 0) * shared.Power(bottom[0], modulo-2, modulo) % modulo
}

func palindromes(counts []int, place int, hasEnd bool) int {
	size := len(counts) - 1
	reds := powersOf(24, size)
	greens := powersOf(25, size/2+1)
	over := make([]int, 2*size+5)

	for red := range size {
		count := counts[red] % modulo
		green := (size - red + 1) / 2

		if count == 0 {
			continue
		}

		for index, value := range product(reds[size-red], greens[size/2+1-green]) {
			over[red+green+index] = (over[red+green+index] + value*count) % modulo
		}
	}

	under := product(reds[size], greens[size/2+1])

	if hasEnd {
		under = product(under, []int{1, modulo - 26})
	}

	return coefficient(over, under, place)
}

func main() {
	text := shared.ReadText()
	size := len(text)
	length := size + shared.ReadInt()
	paths := make([][][]int, size)

	for left := range paths {
		paths[left] = make([][]int, size)

		for right := range paths[left] {
			paths[left][right] = make([]int, size+1)
		}
	}

	ends, pairs := make([]int, size+1), make([]int, size+1)
	paths[0][size-1][0] = 1

	for span := size - 1; span >= 0; span-- {
		for left := 0; left+span < size; left++ {
			right := left + span

			for red := range size {
				count := paths[left][right][red] % modulo

				if count == 0 {
					continue
				}
				if text[left] != text[right] {
					paths[left+1][right][red+1] += count
					paths[left][right-1][red+1] += count
				} else if span > 1 {
					paths[left+1][right-1][red] += count
				} else {
					ends[red] += count
					pairs[red] += span * count
				}
			}
		}
	}

	answer := palindromes(ends, (length+1)/2, true)

	if length%2 == 1 {
		answer = (answer - palindromes(pairs, (length+1)/2, false) + modulo) % modulo
	}

	fmt.Println(answer)
}
