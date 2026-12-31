package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	people := shared.ReadInt()
	rows := make([][]string, 4)
	taken := 0

	for column := range 11 {
		for row := range 4 {
			if row == 2 && column > 0 {
				continue
			}

			seat := "#"

			if taken < people {
				seat = "O"
			}

			rows[row] = append(rows[row], seat)
			taken++
		}
	}

	fmt.Println("+------------------------+")
	fmt.Printf("|%s.|D|)\n", strings.Join(rows[0], "."))
	fmt.Printf("|%s.|.|\n", strings.Join(rows[1], "."))
	fmt.Printf("|%s.......................|\n", strings.Join(rows[2], "."))
	fmt.Printf("|%s.|.|)\n", strings.Join(rows[3], "."))
	fmt.Println("+------------------------+")
}
