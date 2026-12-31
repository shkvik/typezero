package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

const far = 1_000_000_000

type edge struct {
	to, room, cost int
}

type network struct {
	edges []edge
	near  [][]int
}

func (n *network) connect(from, to, room, cost int) {
	n.near[from] = append(n.near[from], len(n.edges))
	n.edges = append(n.edges, edge{to, room, cost})
	n.near[to] = append(n.near[to], len(n.edges))
	n.edges = append(n.edges, edge{from, 0, -cost})
}

// cheapest gives the least cost of the largest flow.
func (n *network) cheapest(source, sink int) int {
	total := 0

	for {
		costs := slices.Repeat([]int{far}, len(n.near))
		through := make([]int, len(n.near))
		queue := []int{source}
		costs[source] = 0

		for head := 0; head < len(queue); head++ {
			vertex := queue[head]

			for _, index := range n.near[vertex] {
				own := n.edges[index]
				cost := costs[vertex] + own.cost

				if own.room > 0 && cost < costs[own.to] {
					costs[own.to] = cost
					through[own.to] = index
					queue = append(queue, own.to)
				}
			}
		}
		if costs[sink] == far {
			return total
		}

		total += costs[sink]

		for vertex := sink; vertex != source; {
			index := through[vertex]
			n.edges[index].room--
			n.edges[index^1].room++
			vertex = n.edges[index^1].to
		}
	}
}

func main() {
	shared.ReadInt()
	text := shared.ReadText()
	beauty := shared.ReadInts()
	half := len(text) / 2
	source, sink := half+26, half+27
	all := &network{near: make([][]int, half+28)}

	for letter := range 26 {
		own := byte('a' + letter)
		all.connect(source, letter, strings.Count(text, string(own)), 0)

		for pair := range half {
			gain := 0

			for _, place := range []int{pair, len(text) - 1 - pair} {
				if text[place] == own {
					gain = max(gain, beauty[place])
				}
			}

			all.connect(letter, 26+pair, 1, -gain)
		}
	}

	for pair := range half {
		all.connect(26+pair, sink, 2, 0)
	}

	fmt.Println(-all.cheapest(source, sink))
}
