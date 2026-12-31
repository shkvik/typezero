package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	songs, total := shared.ReadPair()
	times, genres := make([]int, songs), make([]int, songs)

	for index := range songs {
		times[index], genres[index] = shared.ReadPair()
	}

	ways := make([][4]int, 1<<songs)
	ways[0][0] = 1
	answer := 0

	for mask, counts := range ways {
		time := 0

		for index, own := range times {
			time += mask >> index & 1 * own
		}

		for last, count := range counts {
			count %= modulo

			if time == total {
				answer += count
			}

			for index, genre := range genres {
				if mask>>index&1 == 0 && genre != last {
					ways[mask|1<<index][genre] += count
				}
			}
		}
	}

	fmt.Println(answer % modulo)
}
