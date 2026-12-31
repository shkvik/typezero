package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// take puts one more song into the sets of so many songs with such times.
func take(more, less []int, time int) {
	for sum := time; sum < len(more); sum++ {
		more[sum] = (more[sum] + less[sum-time]) % modulo
	}
}

func newRows(rows, width int) [][]int {
	table := make([][]int, rows)

	for row := range table {
		table[row] = make([]int, width)
	}

	return table
}

// ordersOf gives the orders of so many songs of each genre by the genre of the last one, where no neighbours are the
// same.
func ordersOf(a, b, c int) [][][][3]int {
	orders := make([][][][3]int, a+1)

	for x := range orders {
		orders[x] = make([][][3]int, b+1)

		for y := range orders[x] {
			orders[x][y] = make([][3]int, c+1)

			for z := range orders[x][y] {
				if x+y+z == 1 {
					orders[x][y][z] = [3]int{x, y, z}
					continue
				}

				own := &orders[x][y][z]

				if x > 0 {
					before := orders[x-1][y][z]
					own[0] = (before[1] + before[2]) % modulo
				}
				if y > 0 {
					before := orders[x][y-1][z]
					own[1] = (before[0] + before[2]) % modulo
				}
				if z > 0 {
					before := orders[x][y][z-1]
					own[2] = (before[0] + before[1]) % modulo
				}
			}
		}
	}

	return orders
}

func main() {
	songs, total := shared.ReadPair()
	var lists [3][]int

	for range songs {
		time, genre := shared.ReadPair()
		lists[genre-1] = append(lists[genre-1], time)
	}

	a, b, c := len(lists[0]), len(lists[1]), len(lists[2])
	both, alone := make([][][]int, a+1), newRows(c+1, total+1)

	for row := range both {
		both[row] = newRows(b+1, total+1)
	}

	both[0][0][0], alone[0][0] = 1, 1

	for _, time := range lists[0] {
		for row := a; row >= 1; row-- {
			take(both[row][0], both[row-1][0], time)
		}
	}

	for _, time := range lists[1] {
		for _, row := range both {
			for column := b; column >= 1; column-- {
				take(row[column], row[column-1], time)
			}
		}
	}

	for _, time := range lists[2] {
		for row := c; row >= 1; row-- {
			take(alone[row], alone[row-1], time)
		}
	}

	factorials := shared.NewFactorials(songs, modulo)
	answer := 0

	for x, plane := range ordersOf(a, b, c) {
		for y, line := range plane {
			for z, own := range line {
				orders := (own[0] + own[1] + own[2]) % modulo

				if orders == 0 {
					continue
				}

				ways := 0

				for sum, pair := range both[x][y] {
					ways = (ways + pair*alone[z][total-sum]) % modulo
				}

				arranged := factorials.Of(x) * factorials.Of(y) % modulo * factorials.Of(z) % modulo
				answer = (answer + orders*arranged%modulo*ways) % modulo
			}
		}
	}

	fmt.Println(answer)
}
