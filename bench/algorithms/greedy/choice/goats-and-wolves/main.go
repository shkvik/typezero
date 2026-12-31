package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

// What is on the bank of a state besides the wolves: all the goats, as many goats as wolves, no goats.
const (
	full = 0
	same = 1
	none = 2
)

type banks struct {
	animals, width     int
	steps, next, queue []int
}

// free gives the first place from the given one on that is not visited yet.
func (b *banks) free(place int) int {
	root := place

	for b.next[root] != root {
		root = b.next[root]
	}

	for place != root {
		place, b.next[place] = b.next[place], root
	}

	return root
}

func (b *banks) visit(place, count int) {
	if b.steps[place] == -1 {
		b.steps[place] = count
		b.next[place] = place + 1
		b.queue = append(b.queue, place)
	}
}

// reach visits the other bank when from "low" to "high" wolves stay here.
func (b *banks) reach(side, kind, low, high, count int) {
	to := min(b.animals, b.animals-low)
	other := (1 - side) * 3
	start := (other + 2 - kind) * b.width

	for wolves := max(0, b.animals-high); wolves <= to; {
		wolves = b.free(start+wolves) - start

		if wolves > to {
			break
		}

		b.visit(start+wolves, count)

		if kind == same && wolves == b.animals {
			b.visit((other+full)*b.width+wolves, count)
		}
		if kind == same && wolves == 0 {
			b.visit((other+none)*b.width, count)
		}
	}
}

func main() {
	animals, room := shared.ReadPair()
	width := animals + 2
	own := banks{animals: animals, width: width, steps: slices.Repeat([]int{-1}, 6*width)}

	for place := range own.steps {
		own.next = append(own.next, place)
	}

	own.visit(animals, 0)
	own.visit(width+animals, 0)

	for head := 0; head < len(own.queue); head++ {
		state := own.queue[head]
		count := own.steps[state] + 1
		kind, side, wolves := state/width%3, state/width/3, state%width

		switch kind {
		case full:
			own.reach(side, full, max(0, wolves-room), wolves-1, count)
			own.reach(side, same, max(0, (animals+wolves-room+1)/2), min(wolves, animals-1), count)

			if animals <= room {
				own.reach(side, none, max(0, wolves-(room-animals)), wolves, count)
			}
		case same:
			own.reach(side, same, max(0, wolves-room/2), wolves-1, count)

			if wolves > 0 {
				own.reach(side, none, max(0, 2*wolves-room), wolves, count)
			}
		default:
			own.reach(side, none, max(0, wolves-room), wolves-1, count)
		}
	}

	best := own.steps[(3+full)*width+animals]

	if other := own.steps[(3+same)*width+animals]; best < 0 || other >= 0 && other < best {
		best = other
	}

	fmt.Println(best)
}
