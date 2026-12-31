package main

import (
	"algorithms/shared"
	"fmt"
)

type sheet struct {
	x1, y1, x2, y2 int
}

func readSheet() sheet {
	ends := shared.ReadInts()

	return sheet{ends[0], ends[1], ends[2], ends[3]}
}

func (s sheet) common(other sheet) sheet {
	return sheet{max(s.x1, other.x1), max(s.y1, other.y1), min(s.x2, other.x2), min(s.y2, other.y2)}
}

func (s sheet) area() int {
	return max(0, s.x2-s.x1) * max(0, s.y2-s.y1)
}

func main() {
	white, first, second := readSheet(), readSheet(), readSheet()
	first, second = white.common(first), white.common(second)

	if white.area() > first.area()+second.area()-first.common(second).area() {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
