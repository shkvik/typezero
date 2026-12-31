package main

import (
	"algorithms/shared"
	"fmt"
)

func isKey(row, column int) bool {
	return row >= 0 && row <= 2 && column >= 0 && column <= 2 || row == 3 && column == 1
}

func main() {
	shared.ReadInt()
	digits := shared.ReadText()
	numbers := 0

	for up := -3; up <= 3; up++ {
		for left := -2; left <= 2; left++ {
			isInside := true

			for _, digit := range digits {
				row, column := int(digit-'1')/3, int(digit-'1')%3

				if digit == '0' {
					row, column = 3, 1
				}

				isInside = isInside && isKey(row+up, column+left)
			}
			if isInside {
				numbers++
			}
		}
	}
	if numbers == 1 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
