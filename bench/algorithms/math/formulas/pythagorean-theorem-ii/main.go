package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func main() {
	longest := shared.ReadInt()
	triangles := 0

	for m := 2; m*m < longest; m++ {
		for k := m%2 + 1; k < m && m*m+k*k <= longest; k += 2 {
			if common(m, k) == 1 {
				triangles += longest / (m*m + k*k)
			}
		}
	}

	fmt.Println(triangles)
}
