package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

const near = 1e-7

type point struct {
	x, y float64
}

type side [2]point

func squared(a, b point) float64 {
	return (a.x-b.x)*(a.x-b.x) + (a.y-b.y)*(a.y-b.y)
}

// moved gives a point after one side is laid on another; the sign says if the figure is turned over.
func moved(own point, from, to side, sign float64) point {
	x, y := own.x-from[0].x, own.y-from[0].y
	sideX, sideY := from[1].x-from[0].x, from[1].y-from[0].y
	newX, newY := to[1].x-to[0].x, to[1].y-to[0].y
	length := sideX*sideX + sideY*sideY
	along, aside := (x*sideX+y*sideY)/length, sign*(y*sideX-x*sideY)/length

	return point{to[0].x + along*newX - aside*newY, to[0].y + along*newY + aside*newX}
}

func joined(points []point, extra ...point) []point {
	result := slices.Clone(points)

	for _, own := range extra {
		if !slices.ContainsFunc(result, func(other point) bool { return squared(own, other) < near }) {
			result = append(result, own)
		}
	}

	return result
}

// attached gives all the ways to join a body to some points by two of them.
func attached(points, body []point) [][]point {
	found := [][]point{}

	for _, from := range points {
		for _, to := range points {
			length := squared(from, to)

			for index, start := range body {
				for _, end := range body[index+1:] {
					if length < near || math.Abs(length-squared(start, end)) >= near {
						continue
					}

					for _, sign := range []float64{1, -1} {
						extra := make([]point, len(body))

						for place, own := range body {
							extra[place] = moved(own, side{start, end}, side{from, to}, sign)
						}

						found = append(found, joined(points, extra...))
					}
				}
			}
		}
	}

	return found
}

// chain gives the fewest points if the others are joined one after another in the given order.
func chain(points []point, others ...[]point) int {
	if len(others) == 0 {
		return len(points)
	}

	best := 9

	for _, body := range attached(points, others[0]) {
		best = min(best, chain(body, others[1:]...))
	}

	return best
}

func isClosed(sides []float64) bool {
	sum := 0.0

	for _, length := range sides {
		sum += length
	}

	return 2*slices.Max(sides) <= sum+near
}

// canClose says if some distances of the bodies, one of each, can make a closed line.
func canClose(sides []float64, bodies ...[]point) bool {
	if len(bodies) == 0 {
		return isClosed(sides)
	}

	for index, from := range bodies[0] {
		for _, to := range bodies[0][index+1:] {
			if canClose(append(sides, math.Sqrt(squared(from, to))), bodies[1:]...) {
				return true
			}
		}
	}

	return false
}

func bestOfThree(ships ...[]point) int {
	best := 7

	if canClose([]float64{}, ships...) {
		best = 6
	}

	for last, own := range ships {
		one, other := ships[(last+1)%3], ships[(last+2)%3]
		best = min(best, chain(one, other)+2, chain(one, other, own))
	}

	return best
}

func twoBodies(a, b, c, d []point) int {
	others := attached(c, d)
	best := 9

	for _, body := range attached(a, b) {
		if canClose([]float64{}, body, c, d) {
			best = min(best, len(body)+3)
		}

		for _, other := range others {
			best = min(best, len(body)+len(other)-1, chain(body, other))
		}
	}

	return best
}

// tops gives the places of the third corner, if a side of a ship is laid on the goal.
func tops(ship []point, place int, goal side) []point {
	own, top, back := side{ship[place], ship[(place+1)%3]}, ship[(place+2)%3], side{goal[1], goal[0]}

	return []point{moved(top, own, goal, 1), moved(top, own, back, 1), moved(top, own, goal, -1), moved(top, own, back, -1)}
}

// ring puts three ships around a triangle of their sides, the last one is joined to them.
func ring(last []point, ships ...[]point) int {
	best := 9

	for code := range 27 {
		places := []int{code % 3, code / 3 % 3, code / 9}
		sides, lengths := make([]float64, 3), make([]float64, 3)

		for index, place := range places {
			sides[index] = squared(ships[index][place], ships[index][(place+1)%3])
			lengths[index] = math.Sqrt(sides[index])
		}
		if !isClosed(lengths) {
			continue
		}

		x := (sides[0] + sides[2] - sides[1]) / (2 * lengths[0])
		p, q, r := point{}, point{lengths[0], 0}, point{x, math.Sqrt(max(0, sides[2]-x*x))}

		for _, first := range tops(ships[0], places[0], side{p, q}) {
			for _, second := range tops(ships[1], places[1], side{q, r}) {
				for _, third := range tops(ships[2], places[2], side{r, p}) {
					best = min(best, chain(joined([]point{p, q, r}, first, second, third), last))
				}
			}
		}
	}

	return best
}

func main() {
	var ships [4][]point

	for index := range ships {
		numbers := shared.ReadInts()

		for place := 0; place < 6; place += 2 {
			ships[index] = append(ships[index], point{float64(numbers[place]), float64(numbers[place+1])})
		}
	}

	best := 9

	if canClose([]float64{}, ships[:]...) {
		best = 8
	}

	for first, own := range ships {
		a, b, c := ships[(first+1)%4], ships[(first+2)%4], ships[(first+3)%4]
		best = min(best, bestOfThree(a, b, c)+2, ring(own, a, b, c))

		for second := first + 1; second < 4; second++ {
			rest := [][]point{}

			for index, other := range ships {
				if index != first && index != second {
					rest = append(rest, other)
				}
			}

			best = min(best, chain(own, ships[second], rest[0], rest[1]), chain(own, ships[second], rest[1], rest[0]))
			best = min(best, twoBodies(own, ships[second], rest[0], rest[1]))
		}
	}

	fmt.Println(best)
}
