package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	field := []string{shared.ReadText(), shared.ReadText(), shared.ReadText(), shared.ReadText()}
	canWin := false

	for row := range 4 {
		for column := range 4 {
			for _, step := range [][2]int{{0, 1}, {1, 0}, {1, 1}, {1, -1}} {
				counts := map[byte]int{}

				for index := range 3 {
					y, x := row+index*step[0], column+index*step[1]

					if y < 4 && x >= 0 && x < 4 {
						counts[field[y][x]]++
					}
				}

				canWin = canWin || counts['x'] == 2 && counts['.'] == 1
			}
		}
	}
	if canWin {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
