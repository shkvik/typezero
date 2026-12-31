package main

import (
	"algorithms/shared"
	"fmt"
)

type vector struct {
	x, y int
}

func (v vector) turned() vector {
	return vector{v.y, -v.x}
}

func (v vector) dot(other vector) int {
	return v.x*other.x + v.y*other.y
}

// isMadeOf says if a vector is a sum of steps that can be turned.
func (v vector) isMadeOf(step vector) bool {
	size := step.dot(step)

	if size == 0 {
		return v == vector{}
	}

	return v.dot(step)%size == 0 && v.dot(step.turned())%size == 0
}

func main() {
	var from, to, step vector

	for _, own := range []*vector{&from, &to, &step} {
		own.x, own.y = shared.ReadPair()
	}

	isFound := false

	for range 4 {
		isFound = isFound || vector{to.x - from.x, to.y - from.y}.isMadeOf(step)
		from = from.turned()
	}
	if isFound {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
