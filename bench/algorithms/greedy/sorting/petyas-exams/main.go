package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type exam struct{ start, day, needed, number int }

func main() {
	days, count := shared.ReadPair()
	plan := make([]int, days+1)
	exams := make([]exam, count)

	for index := range exams {
		start, day, needed := shared.ReadTriple()
		exams[index] = exam{start, day, needed, index + 1}
		plan[day] = count + 1
	}

	slices.SortFunc(exams, func(a, b exam) int { return a.day - b.day })

	for today := 1; today <= days; today++ {
		if plan[today] != 0 {
			continue
		}

		next := slices.IndexFunc(exams, func(own exam) bool {
			return own.start <= today && today < own.day && own.needed > 0
		})

		if next >= 0 {
			plan[today] = exams[next].number
			exams[next].needed--
		}
	}
	if slices.ContainsFunc(exams, func(own exam) bool { return own.needed > 0 }) {
		fmt.Println(-1)

		return
	}

	for _, number := range plan[1:] {
		fmt.Print(number, " ")
	}
}
