package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

// A state in bits: three places of 6 bits, then the marks "moved", "lifted", "thrown" and
// "holds the one after the next" of the three people.
type search struct {
	moves, throws [3]int
	seen          []uint64
	stack         []int
	best          int
}

func placeOf(state, who int) int {
	return state >> (6 * who) & 63
}

func flag(state, bit int) bool {
	return state>>(18+bit)&1 == 1
}

func heldBy(state, who int) int {
	if !flag(state, 3+who) || flag(state, 6+who) {
		return -1
	}
	if flag(state, 9+who) {
		return (who + 2) % 3
	}

	return (who + 1) % 3
}

func (s *search) visit(state int) {
	word, bit := state>>6, uint64(1)<<(state&63)

	if s.seen[word]&bit == 0 {
		s.seen[word] |= bit
		s.stack = append(s.stack, state)
	}
}

func (s *search) placed(state, who, place int) int {
	s.best = max(s.best, place)

	return state&^(63<<(6*who)) | min(place, 63)<<(6*who)
}

func (s *search) explore(state int) {
	held := []int{heldBy(state, 0), heldBy(state, 1), heldBy(state, 2)}

	for who := range 3 {
		if slices.Contains(held, who) {
			continue
		}
		if held[who] < 0 {
			s.move(state, who)
			s.lift(state, who, held)
		} else {
			s.throw(state, who, held[who], held[held[who]])
		}
	}
}

func (s *search) move(state, who int) {
	if flag(state, who) {
		return
	}

	place := placeOf(state, who)

	for goal := max(1, place-s.moves[who]); goal <= place+s.moves[who]; goal++ {
		if goal != placeOf(state, (who+1)%3) && goal != placeOf(state, (who+2)%3) {
			s.visit(s.placed(state, who, goal) | 1<<(18+who))
		}
	}
}

func (s *search) lift(state, who int, held []int) {
	if flag(state, 3+who) {
		return
	}

	place := placeOf(state, who)

	for turn := 1; turn <= 2; turn++ {
		other := (who + turn) % 3

		if shared.Abs(placeOf(state, other)-place) != 1 || slices.Contains(held, other) {
			continue
		}

		lifted := s.placed(state|1<<(21+who)|(turn-1)<<(27+who), other, place)

		if held[other] >= 0 {
			lifted = s.placed(lifted, held[other], place)
		}

		s.visit(lifted)
	}
}

func (s *search) throw(state, who, load, second int) {
	place := placeOf(state, who)
	third := 3 - who - load

	for goal := max(1, place-s.throws[who]); goal <= place+s.throws[who]; goal++ {
		if goal == place || second < 0 && goal == placeOf(state, third) {
			continue
		}

		freed := (state | 1<<(24+who)) &^ (1 << (27 + who))
		thrown := s.placed(freed, load, goal)

		if second >= 0 {
			thrown = s.placed(thrown, second, goal)
		}

		s.visit(thrown)
	}
}

func main() {
	s := search{seen: make([]uint64, 1<<24)}
	start := 0

	for who := range 3 {
		var place int
		place, s.moves[who], s.throws[who] = shared.ReadTriple()
		s.best = max(s.best, place)
		start |= place << (6 * who)
	}

	s.stack = []int{start}

	for len(s.stack) > 0 {
		state := s.stack[len(s.stack)-1]
		s.stack = s.stack[:len(s.stack)-1]
		s.explore(state)
	}

	fmt.Println(s.best)
}
