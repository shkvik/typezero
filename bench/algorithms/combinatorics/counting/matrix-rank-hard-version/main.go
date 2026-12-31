package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
)

const modulo = 998_244_353

func main() {
	size, base, limit := shared.ReadTriple()
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()
	whole := shared.Power(base, size, modulo)
	ways, share := 1, 1
	fmt.Fprint(out, ways)

	for range limit {
		free := (whole - share + modulo) % modulo
		next := share * base % modulo
		bases := share * (next - 1 + modulo) % modulo

		if free == 0 || ways == 0 {
			ways = 0
		} else {
			ways = ways * (free * free % modulo) % modulo * shared.Power(bases, modulo-2, modulo) % modulo
		}

		fmt.Fprint(out, " ", ways)
		share = next
	}

	fmt.Fprintln(out)
}
