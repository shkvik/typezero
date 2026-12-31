package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"sort"
)

type part struct{ from, value int }

// talismans are parts of equal values; the last one has the end of the row.
type talismans struct{ parts []part }

func (t *talismans) split(place int) int {
	after := sort.Search(len(t.parts), func(index int) bool { return t.parts[index].from > place })
	own := t.parts[after-1]

	if own.from == place {
		return after - 1
	}

	t.parts = slices.Insert(t.parts, after, part{place, own.value})

	return after
}

func (t *talismans) lengthOf(index int) int {
	return t.parts[index+1].from - t.parts[index].from
}

func (t *talismans) smallest(from, to, rank int) int {
	found := []part{}

	for index := from; index < to; index++ {
		found = append(found, part{t.lengthOf(index), t.parts[index].value})
	}

	slices.SortFunc(found, func(a, b part) int { return a.value - b.value })

	for _, own := range found {
		rank -= own.from

		if rank <= 0 {
			return own.value
		}
	}

	return 0
}

func (t *talismans) sum(from, to, exponent, modulo int) int {
	total := 0

	for index := from; index < to; index++ {
		own := shared.Power(t.parts[index].value%modulo, exponent, modulo)
		total = (total + own*t.lengthOf(index)) % modulo
	}

	return total
}

func main() {
	numbers := shared.ReadInts()
	size, operations, state, most := numbers[0], numbers[1], numbers[2], numbers[3]
	next := func(limit int) int {
		value := state
		state = (value*7 + 13) % 1_000_000_007

		return value % limit
	}

	row := talismans{}

	for place := 1; place <= size; place++ {
		row.parts = append(row.parts, part{place, next(most) + 1})
	}

	row.parts = append(row.parts, part{size + 1, 0})

	for range operations {
		kind := next(4) + 1
		one := next(size) + 1
		other := next(size) + 1
		left, right := min(one, other), max(one, other)
		limit, y := most, 1

		if kind == 3 {
			limit = right - left + 1
		}

		x := next(limit) + 1

		if kind == 4 {
			y = next(most) + 1
		}

		from := row.split(left)
		to := row.split(right + 1)

		switch kind {
		case 1:
			for index := from; index < to; index++ {
				row.parts[index].value += x
			}
		case 2:
			row.parts = slices.Replace(row.parts, from, to, part{left, x})
		case 3:
			fmt.Println(row.smallest(from, to, x))
		default:
			fmt.Println(row.sum(from, to, x, y))
		}
	}
}
