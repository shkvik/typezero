package main

import (
	"algorithms/shared"
	"fmt"
)

type matrix [6][6]int

// step is what a second does with the place, the speed, the time and the unit.
var step = matrix{
	{2, 1, 1, 0, 1, 2},
	{1, 2, 0, 1, 1, 2},
	{1, 1, 1, 0, 1, 2},
	{1, 1, 0, 1, 1, 2},
	{0, 0, 0, 0, 1, 1},
	{0, 0, 0, 0, 0, 1},
}

func product(one, other matrix, size int) matrix {
	var result matrix

	for row := range 6 {
		for column := range 6 {
			for middle := range 6 {
				result[row][column] = (result[row][column] + one[row][middle]*other[middle][column]) % size
			}
		}
	}

	return result
}

func main() {
	numbers := shared.ReadInts()
	size := numbers[0]
	square := step
	var result matrix

	for index := range 6 {
		result[index][index] = 1
	}

	for left := numbers[5]; left > 0; left /= 2 {
		if left%2 == 1 {
			result = product(result, square, size)
		}

		square = product(square, square, size)
	}

	start := []int{numbers[1] - 1, numbers[2] - 1, numbers[3], numbers[4], 0, 1}
	coordinate := func(row int) int {
		sum := 0

		for index, own := range start {
			sum = (sum + (own%size+size)%size*result[row][index]) % size
		}

		return sum + 1
	}

	fmt.Println(coordinate(0), coordinate(1))
}
