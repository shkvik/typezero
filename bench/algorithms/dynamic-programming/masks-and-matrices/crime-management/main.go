package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
)

const modulo = 12345

func product(one, other [][]int) [][]int {
	result := make([][]int, len(one))

	for row, line := range one {
		result[row] = make([]int, len(other))

		for middle, value := range line {
			if value == 0 {
				continue
			}

			for column, own := range other[middle] {
				result[row][column] = (result[row][column] + value*own) % modulo
			}
		}
	}

	return result
}

func main() {
	crimes, conditions := shared.ReadPair()
	kinds := map[string][]int{}

	for range conditions {
		words := shared.ReadWords()
		times, _ := strconv.Atoi(words[1])
		kinds[words[0]] = append(kinds[words[0]], times)
	}

	// A state is the number of crimes of each kind modulo the product of its conditions.
	groups, cycles, size := [][]int{}, []int{}, 1

	for _, list := range kinds {
		cycle := 1

		for _, times := range list {
			cycle *= times
		}

		groups, cycles = append(groups, list), append(cycles, cycle)
		size *= cycle
	}

	square := make([][]int, size)

	for state := range square {
		square[state] = make([]int, size)
		unit := 1

		for _, cycle := range cycles {
			if own := state / unit % cycle; own == cycle-1 {
				square[state][state-own*unit]++
			} else {
				square[state][state+unit]++
			}

			unit *= cycle
		}
	}

	row := [][]int{make([]int, size)}
	row[0][0] = 1

	for left := crimes; left > 0; left /= 2 {
		if left%2 == 1 {
			row = product(row, square)
		}
		if left > 1 {
			square = product(square, square)
		}
	}

	total := 0

	for state, count := range row[0] {
		isFree := true

		for index, list := range groups {
			own := state % cycles[index]
			state /= cycles[index]
			isFree = isFree && slices.ContainsFunc(list, func(times int) bool { return own%times == 0 })
		}
		if isFree {
			total += count
		}
	}

	fmt.Println(total % modulo)
}
