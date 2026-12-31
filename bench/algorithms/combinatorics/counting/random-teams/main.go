package main

import (
	"algorithms/shared"
	"fmt"
)

func pairs(count int) int {
	return count * (count - 1) / 2
}

func main() {
	people, teams := shared.ReadPair()
	size, extra := people/teams, people%teams
	fmt.Println(extra*pairs(size+1)+(teams-extra)*pairs(size), pairs(people-teams+1))
}
