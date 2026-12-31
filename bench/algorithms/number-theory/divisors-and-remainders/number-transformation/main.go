package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func seconds(start, goal, most int) int {
	steps := []int{0}

	for value := goal + 1; value <= start; value++ {
		least := value - 1

		for divisor := 2; divisor <= most; divisor++ {
			if next := value - value%divisor; next >= goal {
				least = min(least, next)
			}
		}

		steps = append(steps, steps[least-goal]+1)
	}

	return steps[start-goal]
}

func main() {
	from, to, most := shared.ReadTriple()
	block := 1

	for divisor := 2; divisor <= most; divisor++ {
		block = block / common(block, divisor) * divisor
	}

	blocks := from/block - to/block

	if blocks == 0 {
		fmt.Println(seconds(from%block, to%block, most))

		return
	}

	middle := (blocks - 1) * seconds(block, 0, most)
	fmt.Println(seconds(from%block, 0, most) + middle + seconds(block, to%block, most))
}
