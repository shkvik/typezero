package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

// least gives the least number of Fibonacci numbers with such a sum.
func least(numbers []int, sum int) int {
	count := 0

	for index := len(numbers) - 1; index >= 1; index-- {
		if numbers[index] <= sum {
			sum -= numbers[index]
			count++
		}
	}

	return count
}

func main() {
	chips, points, cost := shared.ReadTriple()
	numbers := []int{1, 1}

	for numbers[len(numbers)-1] <= 55*chips {
		numbers = append(numbers, numbers[len(numbers)-1]+numbers[len(numbers)-2])
	}

	heaviest := numbers[points-1]
	// The ways to put the taken chips on the first points, by the sum.
	cells := make([][]int, points)

	for point := range cells {
		cells[point] = make([]int, heaviest*chips+1)
		cells[point][0] = 1
	}

	for taken := 1; taken <= chips; taken++ {
		for point, row := range cells {
			step := numbers[point]

			for sum := heaviest * taken; sum >= 0; sum-- {
				total := 0

				if point > 0 {
					total = cells[point-1][sum]
				}
				if sum >= step {
					total += row[sum-step]
				}

				row[sum] = total % modulo
			}
		}
	}

	total := 0

	for sum, ways := range cells[points-1] {
		if least(numbers, sum) == cost {
			total = (total + ways) % modulo
		}
	}

	fmt.Println(total)
}
