package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	pages := map[int]bool{}

	for _, page := range strings.Split(shared.ReadText(), ",") {
		number, _ := strconv.Atoi(page)
		pages[number] = true
	}

	parts := []string{}

	for page := 1; page <= 1000; page++ {
		if !pages[page] {
			continue
		}

		start := page

		for pages[page+1] {
			page++
		}

		part := strconv.Itoa(start)

		if start != page {
			part += "-" + strconv.Itoa(page)
		}

		parts = append(parts, part)
	}

	fmt.Println(strings.Join(parts, ","))
}
