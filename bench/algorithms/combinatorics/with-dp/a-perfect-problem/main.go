package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

// countWith gives the arrays with the given smallest number, over the factorial of their size.
func countWith(size, smallest int, inverses []int, modulo int) int {
	ways := make([][]int, size+1)

	for count := range ways {
		ways[count] = make([]int, smallest+1)

		if count > 0 && count <= smallest {
			ways[count][0] = inverses[count]
		}
	}

	for value := smallest + 1; value <= size+1; value++ {
		extra := value - smallest
		next := make([][]int, size+1)

		for count, row := range ways {
			next[count] = slices.Clone(row)
		}

		for count := 1; count <= size; count++ {
			for sum, way := range ways[count] {
				if way == 0 {
					continue
				}

				for taken := 1; count+taken <= size; taken++ {
					total, all := sum+taken*extra, count+taken

					if total > smallest || total > smallest*(value-all) {
						break
					}

					next[all][total] = (next[all][total] + way*inverses[taken]) % modulo
				}
			}
		}

		ways = next
	}

	return shared.Sum(ways[size]) % modulo
}

func main() {
	size, modulo := shared.ReadPair()
	inverses := []int{1}

	for index := 1; index <= size; index++ {
		inverses = append(inverses, inverses[index-1]*shared.Power(index, modulo-2, modulo)%modulo)
	}

	total := 0

	for smallest := 1; smallest <= size; smallest++ {
		if rest := size - smallest; rest*(rest+1)/2 <= smallest {
			total += countWith(size, smallest, inverses, modulo)
		}
	}

	for index := 1; index <= size; index++ {
		total = total * index % modulo
	}

	fmt.Println((total + 1) % modulo)
}
