package main

import (
	"algorithms/shared"
	"fmt"
)

type pipe struct{ least, most, active int }

func pour(pipes [][]pipe, from, to, left, code, paid int, goals map[int]int) {
	if to == len(pipes) {
		if left == 0 || from == 0 {
			goals[code] = max(goals[code], paid)
		}

		return
	}

	own := pipes[from][to]

	for flow := own.least; flow <= own.most; flow++ {
		if from > 0 && flow > left {
			break
		}

		cost := 0

		if flow > 0 {
			cost = own.active + flow*flow
		}

		pour(pipes, from, to+1, left-flow, code+flow<<(5*to), paid+cost, goals)
	}
}

func main() {
	nodes := shared.ReadInt()
	pipes := make([][]pipe, nodes)

	for from := range pipes {
		pipes[from] = make([]pipe, nodes)
	}

	for range nodes * (nodes - 1) / 2 {
		line := shared.ReadInts()
		pipes[line[0]-1][line[1]-1] = pipe{line[2], line[3], line[4]}
	}

	states := map[int]int{}
	pour(pipes, 0, 1, 0, 0, 0, states)

	for node := 1; node+1 < nodes; node++ {
		next := map[int]int{}

		for state, paid := range states {
			amount := state >> (5 * node) & 31
			pour(pipes, node, node+1, amount, state-amount<<(5*node), paid, next)
		}

		states = next
	}

	fuel, sum := -1, -1

	for state, paid := range states {
		amount := state >> (5 * (nodes - 1))

		if fuel < 0 || amount < fuel || amount == fuel && paid > sum {
			fuel, sum = amount, paid
		}
	}

	fmt.Println(fuel, sum)
}
