package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
)

func canShow(cubes [][]int, digits string, used int) bool {
	if digits == "" {
		return true
	}

	digit := int(digits[0] - '0')

	for index, cube := range cubes {
		if used>>index&1 == 0 && slices.Contains(cube, digit) && canShow(cubes, digits[1:], used|1<<index) {
			return true
		}
	}

	return false
}

func main() {
	cubes := make([][]int, shared.ReadInt())

	for index := range cubes {
		cubes[index] = shared.ReadInts()
	}

	value := 1

	for canShow(cubes, strconv.Itoa(value), 0) {
		value++
	}

	fmt.Println(value - 1)
}
