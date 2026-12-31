package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
)

func main() {
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()
	fmt.Fprintln(out, 2)

	for level, most := 2, shared.ReadInt(); level <= most; level++ {
		fmt.Fprintln(out, level*(level+1)*(level+1)-(level-1))
	}
}
