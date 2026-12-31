package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

// point has no signs and its coordinates are in order: all the others behave in the same way.
type point [4]int

const small = 7

func limitOf(moves int) int {
	return moves * (moves + 1) / 2
}

func (p point) sum() int {
	return p[0] + p[1] + p[2] + p[3]
}

// neighbours gives the points that a move of such a length can come from.
func (p point) neighbours(length int) []point {
	result := []point{}

	for place := range p {
		for _, step := range []int{length, -length} {
			other := p
			other[place] = shared.Abs(other[place] + step)
			slices.Sort(other[:])
			result = append(result, other)
		}
	}

	return result
}

func (p point) isBad(moves int, before map[point]bool) bool {
	for _, other := range p.neighbours(moves) {
		if other.sum() <= limitOf(moves-1) && !before[other] {
			return false
		}
	}

	return true
}

func smallPoints(moves int) []point {
	limit := limitOf(moves)
	points := []point{}

	for a := 0; 4*a <= limit; a++ {
		for b := a; a+3*b <= limit; b++ {
			for c := b; a+b+2*c <= limit; c++ {
				for d := c; a+b+c+d <= limit; d++ {
					if (a+b+c+d)%2 == limit%2 {
						points = append(points, point{a, b, c, d})
					}
				}
			}
		}
	}

	return points
}

// badSets gives for each number of moves the near points that can not be reached with it, though their sums are right.
func badSets(most int) []map[point]bool {
	sets := []map[point]bool{{}}

	for moves := 1; moves <= most; moves++ {
		before, bad := sets[moves-1], map[point]bool{}
		points := []point{}

		if moves <= small {
			points = smallPoints(moves)
		} else {
			for own := range before {
				points = append(points, own.neighbours(moves)...)
			}
		}

		for _, own := range points {
			if own.sum() <= limitOf(moves) && own.isBad(moves, before) {
				bad[own] = true
			}
		}

		sets = append(sets, bad)
	}

	return sets
}

// images says how many points of the box are the same as this one.
func (p point) images(sides []int) int {
	seen := map[point]bool{}

	for order := range 256 {
		places := []int{order & 3, order >> 2 & 3, order >> 4 & 3, order >> 6}
		used, fits := 0, true
		var turned point

		for index, place := range places {
			used |= 1 << place
			turned[index] = p[place]
			fits = fits && p[place] <= sides[index]
		}
		if used == 15 && fits {
			seen[turned] = true
		}
	}

	count := len(seen)

	for _, size := range p {
		if size > 0 {
			count *= 2
		}
	}

	return count
}

func firstMoves(sum, from int) int {
	for limitOf(from) < sum || limitOf(from)%2 != sum%2 {
		from++
	}

	return from
}

func main() {
	sides := shared.ReadInts()
	most := shared.Sum(sides)
	counts := []int{1}

	for _, side := range sides {
		next := make([]int, len(counts)+side)

		for sum, count := range counts {
			next[sum] += count

			for size := 1; size <= side; size++ {
				next[sum+size] += 2 * count
			}
		}

		counts = next
	}

	result := 0

	for sum, count := range counts {
		result += count * firstMoves(sum, 0)
	}

	sets := badSets(firstMoves(most, 0) + 12)

	for moves, points := range sets {
		for own := range points {
			sum := own.sum()

			if sum > most || firstMoves(sum, 0) != moves {
				continue
			}

			count := own.images(sides)

			if count == 0 {
				continue
			}

			real := moves

			for real < len(sets) && sets[real][own] {
				real = firstMoves(sum, real+1)
			}

			result += count * (real - moves)
		}
	}

	fmt.Println(result)
}
