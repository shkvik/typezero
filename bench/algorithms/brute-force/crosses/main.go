package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rows, columns, area := shared.ReadTriple()
	total := 0

	for a := 0; 2*a < rows; a++ {
		for b := 0; 2*b < columns; b++ {
			whole := (2*a + 1) * (2*b + 1)

			if whole == area {
				nested := 2*(a+1)*(b+1) - 1
				total += nested * (rows - 2*a) * (columns - 2*b)
			}
			if whole >= area {
				break
			}

			for c := range a {
				step := 2 * (2*c + 1)
				d := b + (area-whole)/step

				if (area-whole)%step == 0 && 2*d < columns {
					total += 2 * (rows - 2*a) * (columns - 2*d)
				}
			}
		}
	}

	fmt.Println(total)
}
