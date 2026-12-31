package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
	"strings"
)

func main() {
	phases := shared.ReadInt()
	high := strings.Count(shared.ReadText(), "1")
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for skill := 1 << high; skill <= 1<<phases-1<<(phases-high)+1; skill++ {
		fmt.Fprint(out, skill, " ")
	}
}
