package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const far = 1_000_000_000

type arc struct {
	from, to, room, cost int
	isSquare             bool
	flow                 int
}

// price is of one more person along the arc, or of one less on the way back.
func (a *arc) price(isBack bool) int {
	sign := 1

	if isBack {
		sign = -1
	}
	if a.isSquare {
		return a.cost * (2*sign*a.flow + 1)
	}

	return a.cost * sign
}

type network struct {
	arcs []arc
	near [][]int
}

func (n *network) connect(from, to, room, cost int, isSquare bool) {
	n.near[from] = append(n.near[from], len(n.arcs))
	n.near[to] = append(n.near[to], len(n.arcs))
	n.arcs = append(n.arcs, arc{from, to, room, cost, isSquare, 0})
}

// send sends one more person in the cheapest way.
func (n *network) send(source, sink int) int {
	costs := slices.Repeat([]int{far}, len(n.near))
	through := make([]int, len(n.near))
	isQueued := make([]bool, len(n.near))
	queue := []int{source}
	costs[source] = 0

	for head := 0; head < len(queue); head++ {
		node := queue[head]
		isQueued[node] = false

		for _, index := range n.near[node] {
			own := &n.arcs[index]
			isBack := own.to == node
			goal, full := own.to, own.room

			if isBack {
				goal, full = own.from, 0
			}
			if own.flow == full {
				continue
			}

			cost := costs[node] + own.price(isBack)

			if cost < costs[goal] {
				costs[goal] = cost
				through[goal] = index

				if !isQueued[goal] {
					isQueued[goal] = true
					queue = append(queue, goal)
				}
			}
		}
	}

	for node := sink; node != source; {
		own := &n.arcs[through[node]]

		if own.to == node {
			own.flow++
			node = own.from
		} else {
			own.flow--
			node = own.to
		}
	}

	return costs[sink]
}

func main() {
	limits := shared.ReadInts()
	crossroads, streets, people, waiting, crowd := limits[0], limits[1], limits[2], limits[3], limits[4]
	time := crossroads + people + 1
	source := crossroads * time
	sink := source + 1
	city := &network{near: make([][]int, sink+1)}

	for _, home := range shared.ReadInts() {
		city.connect(source, (home-1)*time, 1, 0, false)
	}

	for moment := range time {
		city.connect(moment, sink, people, moment*waiting, false)

		for node := moment; node < source && moment+1 < time; node += time {
			city.connect(node, node+1, people, 0, false)
		}
	}

	for range streets {
		x, y := shared.ReadPair()

		for moment := range time - 1 {
			first, second := (x-1)*time+moment, (y-1)*time+moment
			city.connect(first, second+1, people, crowd, true)
			city.connect(second, first+1, people, crowd, true)
		}
	}

	discontent := 0

	for range people {
		discontent += city.send(source, sink)
	}

	fmt.Println(discontent)
}
