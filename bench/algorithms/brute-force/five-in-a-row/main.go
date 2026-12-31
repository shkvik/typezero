package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	field := make([]string, 10)

	for row := range field {
		field[row] = shared.ReadText()
	}

	canWin := false

	for row := range 10 {
		for column := range 10 {
			for _, step := range [][2]int{{0, 1}, {1, 0}, {1, 1}, {1, -1}} {
				counts := map[byte]int{}

				for index := range 5 {
					y, x := row+index*step[0], column+index*step[1]

					if y < 10 && x >= 0 && x < 10 {
						counts[field[y][x]]++
					}
				}

				canWin = canWin || counts['X'] == 4 && counts['.'] == 1
			}
		}
	}
	if canWin {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
