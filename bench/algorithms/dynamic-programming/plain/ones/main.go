package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const digits = 52

// number has up to 52 decimal digits, the highest one first.
type number [digits]int8

type state struct {
	size int
	own  number
}

func (n number) minus(other number) number {
	borrow := int8(0)

	for place := digits - 1; place >= 0; place-- {
		n[place] -= other[place] + borrow
		borrow = 0

		if n[place] < 0 {
			n[place] += 10
			borrow = 1
		}
	}

	return n
}

// ones gives the fewest ones for a number, if the numbers of ones are not longer than so many digits.
func ones(now state, known map[state]int) int {
	if now.size == 1 {
		return int(now.own[digits-2])*10 + int(now.own[digits-1])
	}
	if ready, isKnown := known[now]; isKnown {
		return ready
	}

	var unit number

	for place := digits - now.size; place < digits; place++ {
		unit[place] = 1
	}

	rest, count := now.own, 0

	for slices.Compare(rest[:], unit[:]) >= 0 {
		rest = rest.minus(unit)
		count++
	}

	under := count*now.size + ones(state{now.size - 1, rest}, known)
	over := (count+1)*now.size + ones(state{now.size - 1, unit.minus(rest)}, known)
	known[now] = min(under, over)

	return known[now]
}

func main() {
	var own number
	text := shared.ReadText()

	for place, digit := range text {
		own[digits-len(text)+place] = int8(digit - '0')
	}

	fmt.Println(ones(state{digits - 1, own}, map[state]int{}))
}
