package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

const near = 1e-8

type point struct {
	x, y float64
}

type line struct {
	from, to point
}

func readPoints() []point {
	points, numbers := []point{}, shared.ReadInts()

	for index := 0; index < len(numbers); index += 2 {
		points = append(points, point{float64(numbers[index]), float64(numbers[index+1])})
	}

	return points
}

func (l line) cross(own point) float64 {
	return (l.to.x-l.from.x)*(own.y-l.from.y) - (l.to.y-l.from.y)*(own.x-l.from.x)
}

func (l line) side(own point) int {
	switch value := l.cross(own); {
	case value >= near:
		return 1
	case value <= -near:
		return -1
	}

	return 0
}

// has says if a point is inside of the box of the line.
func (l line) has(own point) bool {
	return own.x >= min(l.from.x, l.to.x)-near && own.x <= max(l.from.x, l.to.x)+near &&
		own.y >= min(l.from.y, l.to.y)-near && own.y <= max(l.from.y, l.to.y)+near
}

func (l line) crosses(other line) bool {
	first, second := l.side(other.from), l.side(other.to)

	if first == 0 && second == 0 {
		return l.has(other.from) || l.has(other.to) || other.has(l.from)
	}

	return first*second <= 0 && other.side(l.from)*other.side(l.to) <= 0
}

func canSee(victor, peter point, wall, mirror line) bool {
	first, second := mirror.side(victor), mirror.side(peter)
	direct := line{victor, peter}

	if !direct.crosses(wall) && (first == 0 && second == 0 || !direct.crosses(mirror)) {
		return true
	}
	if first == 0 || first != second {
		return false
	}

	wide, high := mirror.to.x-mirror.from.x, mirror.to.y-mirror.from.y
	along := func(own point) float64 {
		return ((own.x-mirror.from.x)*wide + (own.y-mirror.from.y)*high) / (wide*wide + high*high)
	}

	own, other := math.Abs(mirror.cross(victor)), math.Abs(mirror.cross(peter))
	place := (along(victor)*other + along(peter)*own) / (own + other)
	middle := point{mirror.from.x + wide*place, mirror.from.y + high*place}
	isInside := place >= -near && place <= 1+near

	return isInside && !line{victor, middle}.crosses(wall) && !line{peter, middle}.crosses(wall)
}

func main() {
	victor, peter := readPoints()[0], readPoints()[0]
	wall, mirror := readPoints(), readPoints()
	isSeen := canSee(victor, peter, line{wall[0], wall[1]}, line{mirror[0], mirror[1]})

	if isSeen {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
