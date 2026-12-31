package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
	"strings"
)

func turned(text string) string {
	letters := []byte(text)
	slices.Reverse(letters)

	return string(letters)
}

// isReached tells if the goal is the core with only ones on both sides.
func isReached(goal, core string) bool {
	for place := 0; place+len(core) <= len(goal); place++ {
		after, isHere := strings.CutPrefix(goal[place:], core)

		if isHere && !strings.Contains(goal[:place]+after, "0") {
			return true
		}
	}

	return false
}

func main() {
	from, to := shared.ReadPair()
	start, goal := strconv.FormatInt(int64(from), 2), strconv.FormatInt(int64(to), 2)
	stripped := strings.TrimRight(start, "0")
	isPossible := from == to

	for _, core := range []string{stripped, turned(stripped), start + "1", turned(start + "1")} {
		isPossible = isPossible || isReached(goal, core)
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
