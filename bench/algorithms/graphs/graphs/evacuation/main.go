package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

const (
	far  = 1000
	none = -1
)

type laboratory struct {
	size   int
	people string
}

func (l *laboratory) isRoom(cell int) bool {
	return l.people[cell] >= '0' && l.people[cell] <= '9'
}

func (l *laboratory) near(cell int) []int {
	row, column := cell/l.size, cell%l.size
	list := []int{}

	if row > 0 && l.isRoom(cell-l.size) {
		list = append(list, cell-l.size)
	}
	if row+1 < l.size && l.isRoom(cell+l.size) {
		list = append(list, cell+l.size)
	}
	if column > 0 && l.isRoom(cell-1) {
		list = append(list, cell-1)
	}
	if column+1 < l.size && l.isRoom(cell+1) {
		list = append(list, cell+1)
	}

	return list
}

// infected tells when the danger comes to each cell.
func (l *laboratory) infected() []int {
	times := slices.Repeat([]int{far}, len(l.people))
	queue := []int{strings.IndexByte(l.people, 'Z')}
	times[queue[0]] = 0

	for head := 0; head < len(queue); head++ {
		for _, next := range l.near(queue[head]) {
			if times[next] == far {
				times[next] = times[queue[head]] + 1
				queue = append(queue, next)
			}
		}
	}

	return times
}

// reachable gives the cells that a person from this one can get to alive.
func (l *laboratory) reachable(start, time int, infected []int) []int {
	steps := slices.Repeat([]int{far}, len(l.people))
	queue := []int{start}
	steps[start] = 0

	for head := 0; head < len(queue); head++ {
		cell := queue[head]
		step := steps[cell] + 1

		if step > time || step > infected[cell] {
			continue
		}

		for _, next := range l.near(cell) {
			if steps[next] == far && step <= infected[next] {
				steps[next] = step
				queue = append(queue, next)
			}
		}
	}

	return queue
}

// rescue is about people of a cell who go to its goals; to take a full one, somebody has to go from it to another.
type rescue struct {
	goals [][]int
	room  []int
	flows [][]int
}

func (r *rescue) one(start int) bool {
	cells := len(r.goals)
	from := slices.Repeat([]int{none}, cells)
	back := slices.Repeat([]int{none}, cells)
	queue := []int{start}
	back[start] = start

	for head := 0; head < len(queue); head++ {
		cell := queue[head]

		for _, goal := range r.goals[cell] {
			if from[goal] != none {
				continue
			}

			from[goal] = cell

			if r.room[goal] > 0 {
				r.room[goal]--

				for place := goal; ; {
					own := from[place]
					r.flows[own][place]++

					if own == start {
						return true
					}

					place = back[own]
					r.flows[own][place]--
				}
			}

			for other := range cells {
				if back[other] == none && r.flows[other][goal] > 0 {
					back[other] = goal
					queue = append(queue, other)
				}
			}
		}
	}

	return false
}

func readField(size int) string {
	field := ""

	for range size {
		field += shared.ReadText()
	}

	return field
}

func countOf(letter byte) int {
	if letter >= '0' && letter <= '9' {
		return int(letter - '0')
	}

	return 0
}

func main() {
	size, time := shared.ReadPair()
	people := &laboratory{size, readField(size)}
	shared.ReadText()
	capsules := readField(size)
	infected := people.infected()
	cells := size * size
	all := &rescue{make([][]int, cells), make([]int, cells), make([][]int, cells)}

	for cell := range cells {
		all.room[cell] = countOf(capsules[cell])
		all.flows[cell] = make([]int, cells)

		if people.isRoom(cell) {
			all.goals[cell] = people.reachable(cell, time, infected)
		}
	}

	saved := 0

	for cell := range cells {
		for left := countOf(people.people[cell]); left > 0 && all.one(cell); left-- {
			saved++
		}
	}

	fmt.Println(saved)
}
