package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

type point struct{ x, y int }

func triangle(size int) int {
	if size <= 0 {
		return 0
	}

	return size * (size + 1) / 2
}

func distances(from, to, mark int) int {
	switch {
	case to <= from:
		return 0
	case from >= mark:
		return triangle(to-mark) - triangle(from-mark)
	case to <= mark:
		return triangle(mark-from-1) - triangle(mark-to-1)
	}

	return triangle(mark-from-1) + triangle(to-mark)
}

type castle struct {
	size      int
	low, high point
}

func (c castle) sensors() [4]point {
	return [4]point{c.low, c.high, {c.low.x, c.high.y}, {c.high.x, c.low.y}}
}

func (c castle) canFinish(from point, left [4]int) bool {
	var needed [4]int

	for index, sensor := range c.sensors() {
		needed[index] = c.spent(from, sensor)
	}
	if needed[0] > left[0] || needed[1] > left[1] || needed[2] > left[2] {
		return false
	}

	width := max(0, c.high.x-max(from.x, c.low.x))
	height := max(0, c.high.y-max(from.y, c.low.y))
	flips := min(width*height, (left[2]-needed[2])/2)

	return needed[3]-2*flips <= left[3]
}

func (c castle) spent(from, sensor point) int {
	place := from
	sum := 0

	for _, corner := range []point{c.low, {c.low.x, c.high.y}, c.high, {c.size, c.size}} {
		if corner.x > place.x {
			sum += distances(place.x, corner.x, sensor.x) + (corner.x-place.x)*shared.Abs(place.y-sensor.y)
			place.x = corner.x
		}
		if corner.y > place.y {
			sum += distances(place.y, corner.y, sensor.y) + (corner.y-place.y)*shared.Abs(place.x-sensor.x)
			place.y = corner.y
		}
	}

	return sum
}

func spend(left [4]int, sensors [4]point, next point) [4]int {
	for index, sensor := range sensors {
		left[index] -= shared.Abs(sensor.x-next.x) + shared.Abs(sensor.y-next.y)
	}

	return left
}

func main() {
	numbers := shared.ReadInts()
	size, limit, a, b, side := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]
	own := castle{size, point{a, b}, point{a + side - 1, b + side - 1}}
	sensors := own.sensors()
	place := point{1, 1}
	left := [4]int{limit, limit, limit, limit}

	if !own.canFinish(place, left) {
		fmt.Println("Impossible")

		return
	}

	var steps strings.Builder

	for place.x < size || place.y < size {
		right := point{place.x + 1, place.y}
		spent := spend(left, sensors, right)

		if place.x < size && own.canFinish(right, spent) {
			place, left = right, spent
			steps.WriteByte('R')
		} else {
			place.y++
			left = spend(left, sensors, place)
			steps.WriteByte('U')
		}
	}

	fmt.Println(steps.String())
}
