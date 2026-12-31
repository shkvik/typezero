package main

import (
	"algorithms/shared"
	"fmt"
)

type point struct {
	x, y int
}

func isWon(now point, vectors []point, limit int, known map[point]bool) bool {
	if now.x*now.x+now.y*now.y > limit*limit {
		return true
	}
	if saved, isKnown := known[now]; isKnown {
		return saved
	}

	result := false

	for _, vector := range vectors {
		result = result || !isWon(point{now.x + vector.x, now.y + vector.y}, vectors, limit, known)
	}

	known[now] = result

	return result
}

func main() {
	numbers := shared.ReadInts()
	vectors := make([]point, numbers[2])

	for index := range vectors {
		vectors[index].x, vectors[index].y = shared.ReadPair()
	}
	if isWon(point{numbers[0], numbers[1]}, vectors, numbers[3], map[point]bool{}) {
		fmt.Println("Anton")
	} else {
		fmt.Println("Dasha")
	}
}
