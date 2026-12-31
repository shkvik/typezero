package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

type point struct {
	x, y int
}

// turned gives the direction after the walls that the robot stands at.
func turned(place, size, direction int) int {
	switch place {
	case 1:
		return 1
	case size:
		return -1
	}

	return direction
}

func way(place, size, direction int) int {
	if direction == 1 {
		return size - place
	}

	return place - 1
}

func main() {
	rows, columns := shared.ReadPair()
	words := shared.ReadWords()
	robot := point{}
	robot.x, _ = strconv.Atoi(words[0])
	robot.y, _ = strconv.Atoi(words[1])
	dx, dy := 1, 1

	if words[2][0] == 'U' {
		dx = -1
	}
	if words[2][1] == 'L' {
		dy = -1
	}

	visited := map[point]bool{}
	paint := 1

	for range 4 * (rows + columns) {
		visited[robot] = true

		if len(visited) == rows+columns-2 {
			fmt.Println(paint)

			return
		}

		dx, dy = turned(robot.x, rows, dx), turned(robot.y, columns, dy)
		distance := min(way(robot.x, rows, dx), way(robot.y, columns, dy))
		robot.x += dx * distance
		robot.y += dy * distance
		paint += distance
	}

	fmt.Println(-1)
}
