package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()
	middle := size / 2
	sum := 0

	for row := range size {
		for column, value := range shared.ReadInts() {
			if row == column || row+column == size-1 || row == middle || column == middle {
				sum += value
			}
		}
	}

	fmt.Println(sum)
}
