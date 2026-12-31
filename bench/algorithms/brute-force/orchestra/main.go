package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	rows, columns, count, least := numbers[0], numbers[1], numbers[2], numbers[3]
	violas := make([][2]int, count)

	for index := range violas {
		violas[index][0], violas[index][1] = shared.ReadPair()
	}

	pictures := 0

	for top := 1; top <= rows; top++ {
		for bottom := top; bottom <= rows; bottom++ {
			for left := 1; left <= columns; left++ {
				for right := left; right <= columns; right++ {
					inside := 0

					for _, place := range violas {
						if place[0] >= top && place[0] <= bottom && place[1] >= left && place[1] <= right {
							inside++
						}
					}
					if inside >= least {
						pictures++
					}
				}
			}
		}
	}

	fmt.Println(pictures)
}
