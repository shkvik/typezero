package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func arrange(text, rest string, orders map[string]bool) {
	if rest == "" {
		orders[text] = true
	}

	for index := range rest {
		if strings.IndexByte(rest, rest[index]) == index {
			arrange(text+rest[index:index+1], rest[:index]+rest[index+1:], orders)
		}
	}
}

func main() {
	orders := map[string]bool{}
	arrange("", shared.ReadText(), orders)
	visited := map[string]bool{}
	ways := 0

	for order := range orders {
		if visited[order] {
			continue
		}

		ways++
		visited[order] = true
		queue := []string{order}

		for head := 0; head < len(queue); head++ {
			for _, turn := range [][]int{{2, 3, 1, 0, 4, 5}, {0, 1, 4, 5, 3, 2}} {
				turned := ""

				for _, place := range turn {
					turned += queue[head][place : place+1]
				}
				if !visited[turned] {
					visited[turned] = true
					queue = append(queue, turned)
				}
			}
		}
	}

	fmt.Println(ways)
}
