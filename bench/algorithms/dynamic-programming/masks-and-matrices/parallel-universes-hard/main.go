package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func inverse(value int) int {
	return shared.Power(value%modulo, modulo-2, modulo)
}

// solve takes equations: the first column has the free terms, each other one has an unknown.
func solve(rows [][]int) []int {
	for index := range rows {
		column, pivot := index+1, index

		for rows[pivot][column] == 0 {
			pivot++
		}

		rows[index], rows[pivot] = rows[pivot], rows[index]
		share := inverse(rows[index][column])

		for place := range rows[index] {
			rows[index][place] = rows[index][place] * share % modulo
		}

		for other, row := range rows {
			factor := modulo - row[column]

			if other == index {
				continue
			}

			for place, own := range rows[index] {
				row[place] = (row[place] + factor*own) % modulo
			}
		}
	}

	values := []int{1}

	for _, row := range rows {
		values = append(values, (modulo-row[0])%modulo)
	}

	return values
}

func expected(length, place, most int) int {
	if place == 1 || place == length {
		return length
	}

	width := most - 1
	known := func(value int) []int {
		row := make([]int, width)
		row[0] = value

		return row
	}

	shares := make([]int, most+2)

	for index := range shares {
		shares[index] = inverse(index)
	}

	// The expected length by the universes to the left and to the right, as a sum of the unknown ones.
	cells, above := make([][][]int, most+1), make([][]int, most)

	for left := range above {
		above[left] = known(left + 1)
		cells[left] = make([][]int, most+1)

		if left > 0 && left < width {
			cells[left][1] = make([]int, width)
			cells[left][1][left] = 1
		}
	}

	rows := [][]int{}

	for right := 1; right < width; right++ {
		before := known(right + 1)

		for left := 1; left+right < most; left++ {
			whole := left + right + 1
			broken := whole * shares[whole-1] % modulo
			next := make([]int, width)

			for index, own := range cells[left][right] {
				cuts := (before[index] + above[left][index]) % modulo
				next[index] = (most*own + (modulo-broken)*cuts) % modulo
				before[index] = (before[index] + own) % modulo
				above[left][index] = (above[left][index] + own) % modulo
			}
			if whole == most {
				rows = append(rows, next)
				continue
			}

			born := (most - whole) * shares[whole+1] % modulo
			first, second := born*(left+1)%modulo, inverse(born*(right+1))

			for index, grown := range cells[left+1][right] {
				next[index] = (next[index] + (modulo-first)*grown) % modulo * second % modulo
			}

			cells[left][right+1] = next
		}
	}

	values := solve(rows)
	sum := 0

	for index, value := range cells[place-1][length-place] {
		sum = (sum + value*values[index]) % modulo
	}

	return sum
}

func main() {
	fmt.Println(expected(shared.ReadTriple()))
}
