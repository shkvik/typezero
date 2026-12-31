package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type graph struct {
	degrees, parts []int
}

// join tells if the edge joins two parts.
func (g *graph) join(from, to int) bool {
	own, other := g.parts[from], g.parts[to]
	g.degrees[from]++
	g.degrees[to]++

	for vertex, part := range g.parts {
		if part == other {
			g.parts[vertex] = own
		}
	}

	return own != other
}

// complete gives the edges that make one cycle of the paths.
func (g *graph) complete() [][2]int {
	added := [][2]int{}

	for from := 1; from < len(g.parts); from++ {
		for to := from + 1; to < len(g.parts); to++ {
			if g.degrees[from] < 2 && g.degrees[to] < 2 && g.parts[from] != g.parts[to] {
				g.join(from, to)
				added = append(added, [2]int{from, to})
			}
		}
	}

	ends := []int{}

	for vertex := 1; vertex < len(g.parts); vertex++ {
		for range 2 - g.degrees[vertex] {
			ends = append(ends, vertex)
		}
	}
	if len(ends) == 2 {
		added = append(added, [2]int{ends[0], ends[1]})
	}

	return added
}

func main() {
	count, edges := shared.ReadPair()
	all := &graph{make([]int, count+1), make([]int, count+1)}

	for vertex := range all.parts {
		all.parts[vertex] = vertex
	}

	cycles := 0

	for range edges {
		from, to := shared.ReadPair()

		if !all.join(from, to) {
			cycles++
		}
	}
	if slices.Max(all.degrees) > 2 || cycles > 1 || cycles == 1 && edges != count {
		fmt.Println("NO")

		return
	}

	added := all.complete()
	fmt.Println("YES")
	fmt.Println(len(added))

	for _, edge := range added {
		fmt.Println(edge[0], edge[1])
	}
}
