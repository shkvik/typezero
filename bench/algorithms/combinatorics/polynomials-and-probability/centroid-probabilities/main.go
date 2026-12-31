package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
)

const modulo = 998_244_353

func main() {
	size := shared.ReadInt()
	factorials := shared.NewFactorials(size, modulo)
	half := (size - 1) / 2
	answers := make([]int, size+1)
	later := 0

	for vertex := size; vertex >= 1; vertex-- {
		large := factorials.Of(size-vertex) * factorials.Of(vertex-1) % modulo

		if vertex > 1 {
			large = large * factorials.Choose(half, vertex-1) % modulo
		}

		share := later * shared.Power(vertex, modulo-2, modulo) % modulo
		answers[vertex] = (large - share + modulo) % modulo
		later = (later + answers[vertex]) % modulo
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for _, answer := range answers[1:] {
		fmt.Fprint(out, answer, " ")
	}
}
