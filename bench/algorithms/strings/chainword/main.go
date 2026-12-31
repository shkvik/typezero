package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

type node struct {
	goals [26]int
	isEnd bool
}

func readTree(count int) []node {
	nodes := make([]node, 1)

	for range count {
		own := 0

		for _, letter := range shared.ReadText() {
			place := letter - 'a'

			if nodes[own].goals[place] == 0 {
				nodes[own].goals[place] = len(nodes)
				nodes = append(nodes, node{})
			}

			own = nodes[own].goals[place]
		}

		nodes[own].isEnd = true
	}

	return nodes
}

func squared(matrix [][]int) [][]int {
	size := len(matrix)
	result := make([][]int, size)

	for row := range size {
		line := make([]int, size)

		for middle, value := range matrix[row] {
			if value == 0 {
				continue
			}

			for column, other := range matrix[middle] {
				line[column] = (line[column] + value*other) % modulo
			}
		}

		result[row] = line
	}

	return result
}

func main() {
	count, length := shared.ReadPair()
	nodes := readTree(count)
	// The pairs of nodes that can be reached; a pair is kept with the smaller node first.
	places := map[[2]int]int{}
	states := [][2]int{}
	placeOf := func(one, other int) int {
		pair := [2]int{min(one, other), max(one, other)}
		place, ok := places[pair]

		if !ok {
			place = len(states)
			places[pair] = place
			states = append(states, pair)
		}

		return place
	}

	edges := [][2]int{}
	placeOf(0, 0)

	for head := 0; head < len(states); head++ {
		for letter := range 26 {
			one := nodes[states[head][0]].goals[letter]
			other := nodes[states[head][1]].goals[letter]

			if one == 0 || other == 0 {
				continue
			}

			edges = append(edges, [2]int{head, placeOf(one, other)})

			if nodes[one].isEnd {
				edges = append(edges, [2]int{head, placeOf(0, other)})
			}
			if nodes[other].isEnd {
				edges = append(edges, [2]int{head, placeOf(one, 0)})
			}
			if nodes[one].isEnd && nodes[other].isEnd {
				edges = append(edges, [2]int{head, 0})
			}
		}
	}

	square := make([][]int, len(states))

	for row := range square {
		square[row] = make([]int, len(states))
	}

	for _, edge := range edges {
		square[edge[0]][edge[1]]++
	}

	row := make([]int, len(states))
	row[0] = 1

	for left := length; left > 0; left /= 2 {
		if left%2 == 1 {
			next := make([]int, len(row))

			for from, value := range row {
				for to, ways := range square[from] {
					next[to] = (next[to] + value*ways) % modulo
				}
			}

			row = next
		}
		if left > 1 {
			square = squared(square)
		}
	}

	fmt.Println(row[0])
}
