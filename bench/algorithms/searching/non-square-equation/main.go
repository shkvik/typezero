package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func digitSum(value int) int {
	sum := 0

	for rest := value; rest > 0; rest /= 10 {
		sum += rest % 10
	}

	return sum
}

func main() {
	size := shared.ReadInt()
	middle := int(math.Sqrt(float64(size)))

	for x := max(1, middle-100); x <= middle+1; x++ {
		if x*(x+digitSum(x)) == size {
			fmt.Println(x)

			return
		}
	}

	fmt.Println(-1)
}
