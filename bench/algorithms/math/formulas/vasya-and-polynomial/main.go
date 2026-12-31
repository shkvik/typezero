package main

import (
	"algorithms/shared"
	"fmt"
)

func isSolved(point, value, twice int) bool {
	if value < 2 || twice < value {
		return false
	}

	sum, scale := 0, 1
	isLarge := false

	for rest := twice; rest > 0; rest /= value {
		digit := rest % value

		if digit > 0 {
			if isLarge || digit > (value-sum)/scale {
				return false
			}

			sum += digit * scale
		}
		if isLarge || scale > value/point {
			isLarge = true
		} else {
			scale *= point
		}
	}

	return sum == value
}

func isPower(value, twice int) bool {
	if value < 2 {
		return false
	}

	rest, count := twice, 0

	for rest%value == 0 {
		rest /= value
		count++
	}

	return rest == 1 && count >= 2
}

func main() {
	point, value, twice := shared.ReadTriple()

	if value == 1 && point == 1 {
		if twice == 1 {
			fmt.Println("inf")
		} else {
			fmt.Println(0)
		}

		return
	}

	count := 0

	for _, way := range []bool{value == twice, isSolved(point, value, twice), point == 1 && isPower(value, twice)} {
		if way {
			count++
		}
	}

	fmt.Println(count)
}
