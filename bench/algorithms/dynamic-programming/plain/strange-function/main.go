package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const modulo = 998_244_353

func partitions(size int, isTriangular bool) int {
	ways := make([]int, size+1)
	ways[0] = 1

	for index := 1; index <= size; index++ {
		part := index

		if isTriangular {
			part = index * (index + 1) / 2
		}

		for sum := part; sum <= size; sum++ {
			ways[sum] = (ways[sum] + ways[sum-part]) % modulo
		}
	}

	return shared.Sum(ways[1:]) % modulo
}

// isPossible says if the shortest sequence that ends with these counts is short enough.
func isPossible(counts []int, size, times int) bool {
	list := counts

	for range times - 1 {
		next, sum := []int{}, 0

		for index, count := range list {
			sum += (index + 1) * count

			if sum > size {
				return false
			}

			next = append(next, slices.Repeat([]int{index + 1}, count)...)
		}
		if len(next) == 1 {
			return true
		}

		slices.Reverse(next)
		list = next
	}

	return shared.Sum(list) <= size
}

func search(counts []int, size, times int) int {
	found := 0

	for count := 1; len(counts) == 0 || count <= counts[len(counts)-1]; count++ {
		next := append(slices.Clone(counts), count)

		if !isPossible(next, size, times) {
			break
		}

		found += 1 + search(next, size, times)
	}

	return found
}

func main() {
	size, times := shared.ReadPair()

	if times <= 2 {
		fmt.Println(partitions(size, times == 2))

		return
	}

	fmt.Println(search([]int{}, size, times) % modulo)
}
