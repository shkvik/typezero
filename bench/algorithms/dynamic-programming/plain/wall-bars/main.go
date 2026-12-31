package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_009

// state is the last bar that can be reached or not and the distances to the last bars of the other poles.
type state struct {
	isOn    bool
	a, b, c int
}

func main() {
	height, reach := shared.ReadPair()
	width := reach + 1
	placeOf := func(own state) int {
		place := (own.a*width+own.b)*width + own.c

		if own.isOn {
			place += width * width * width
		}

		return place
	}

	ways := make([]int, 2*width*width*width)
	ways[placeOf(state{isOn: true})] = 1

	for range height {
		next := make([]int, len(ways))
		add := func(own state, count int) {
			place := placeOf(own)
			next[place] = (next[place] + count) % modulo
		}

		for _, isOn := range []bool{false, true} {
			for a := 0; a <= reach; a++ {
				for b := a; b <= reach; b++ {
					for c := b; c <= reach; c++ {
						count := ways[placeOf(state{isOn, a, b, c})]

						if count == 0 {
							continue
						}

						nearA, nearB, nearC := min(reach, a+1), min(reach, b+1), min(reach, c+1)
						add(state{isOn, nearA, nearB, nearC}, count)

						for _, move := range [][3]int{{a, nearB, nearC}, {b, nearA, nearC}, {c, nearA, nearB}} {
							if isOn {
								add(state{move[0] < reach, 1, move[1], move[2]}, count)
							} else {
								add(state{move[0] < reach, move[1], move[2], reach}, count)
							}
						}
					}
				}
			}
		}

		ways = next
	}

	fmt.Println((shared.Sum(ways) - ways[placeOf(state{false, reach, reach, reach})]) % modulo)
}
