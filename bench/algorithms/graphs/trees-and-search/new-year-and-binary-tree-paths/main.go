package main

import (
	"algorithms/shared"
	"fmt"
)

// straight counts the paths that go only down.
func straight(total int) int {
	paths := 0

	for nodes := 1; nodes < 60; nodes++ {
		least := 1<<nodes - 1

		if least > total {
			break
		}

		rest := total % least

		for length := nodes - 1; length > 0; length-- {
			if more := 1<<length - 1; rest >= more {
				rest -= more
			}
		}
		if rest == 0 {
			paths++
		}
	}

	return paths
}

// choices counts the ways to take so many powers of two from both sides of the path that give the target.
func choices(left, right, taken, target int) int {
	size := max(left, right)

	if target%2 != 0 || target>>(size+1) != 0 {
		return 0
	}

	calm, carried := make([]int, taken+1), make([]int, taken+1)
	calm[0] = 1

	for bit := 1; bit <= size; bit++ {
		wanted := target >> bit & 1
		most := 0

		if bit < left {
			most++
		}
		if bit < right {
			most++
		}

		nextCalm, nextCarried := make([]int, taken+1), make([]int, taken+1)

		for own := range most + 1 {
			ways := 1

			if own == 1 {
				ways = most
			}

			source, goal := carried, nextCarried

			if own%2 == wanted {
				source = calm
			}
			if own == 0 || own == 1 && wanted == 1 {
				goal = nextCalm
			}

			for place := own; place <= taken; place++ {
				goal[place] += ways * source[place-own]
			}
		}

		calm, carried = nextCalm, nextCarried
	}

	return calm[taken]
}

// bent counts the paths that go down to both sides.
func bent(total int) int {
	paths := 0

	for right := 1; right < 52; right++ {
		for left := 1; left < 52; left++ {
			free := total - 1<<right + 1
			share := 2<<left + 2<<right - 3

			if free < share {
				break
			}

			for taken := range left + right - 1 {
				paths += choices(left, right, taken, free%share+taken)
			}
		}
	}

	return paths
}

func main() {
	total := shared.ReadInt()
	fmt.Println(straight(total) + bent(total))
}
