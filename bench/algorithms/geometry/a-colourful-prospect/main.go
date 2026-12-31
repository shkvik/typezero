package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

type circle struct {
	x, y, radius int
}

type point struct {
	x, y float64
}

func meeting(one, other circle) []point {
	x, y := other.x-one.x, other.y-one.y
	square := x*x + y*y
	sum, difference := one.radius+other.radius, one.radius-other.radius

	if square == 0 || square > sum*sum || square < difference*difference {
		return []point{}
	}

	own := one.radius * one.radius
	along := float64(square+own-other.radius*other.radius) / float64(2*square)
	wide, high := float64(x), float64(y)
	middle := point{float64(one.x) + along*wide, float64(one.y) + along*high}

	if square == sum*sum || square == difference*difference {
		return []point{middle}
	}

	aside := math.Sqrt(max(0, float64(own)/float64(square)-along*along))

	return []point{
		{middle.x - aside*high, middle.y + aside*wide},
		{middle.x + aside*high, middle.y - aside*wide},
	}
}

func collect(points, more []point) []point {
	for _, own := range more {
		isNear := func(other point) bool { return math.Abs(other.x-own.x)+math.Abs(other.y-own.y) < 1e-7 }

		if !slices.ContainsFunc(points, isNear) {
			points = append(points, own)
		}
	}

	return points
}

func main() {
	circles := make([]circle, shared.ReadInt())
	parts := make([]int, len(circles))

	for index := range circles {
		circles[index].x, circles[index].y, circles[index].radius = shared.ReadTriple()
		parts[index] = index
	}

	all, arcs := []point{}, 0

	for index, round := range circles {
		own := []point{}

		for other, neighbour := range circles {
			points := meeting(round, neighbour)

			if other == index || len(points) == 0 {
				continue
			}

			own = collect(own, points)
			from, to := parts[index], parts[other]

			for place, part := range parts {
				if part == from {
					parts[place] = to
				}
			}
		}

		arcs += len(own)
		all = collect(all, own)
	}

	slices.Sort(parts)
	fmt.Println(arcs - len(all) + len(slices.Compact(parts)) + 1)
}
