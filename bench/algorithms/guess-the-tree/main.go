package solution

import "slices"

func canBuildTree(sizes []int) bool {
	inner := []int{}

	for _, size := range sizes {
		if size > 1 {
			inner = append(inner, size)
		}
	}

	leaves := len(sizes) - len(inner)
	if len(sizes) == 1 {
		return leaves == 1
	}

	slices.SortFunc(inner, func(first int, second int) int { return second - first })

	if leaves <= len(inner) || len(inner) == 0 || inner[0] != len(sizes) {
		return false
	}

	free := []int{len(sizes) - 1}
	sons := []int{0}

	var place func(index int) bool
	place = func(index int) bool {
		if index == len(inner) {
			for at := range free {
				if free[at]+sons[at] < 2 {
					return false
				}
			}

			return true
		}

		size := inner[index]

		for parent := 0; parent < index; parent++ {
			if free[parent] < size {
				continue
			}

			free[parent] -= size
			sons[parent]++
			free = append(free, size-1)
			sons = append(sons, 0)

			if place(index + 1) {
				return true
			}

			free = free[:len(free)-1]
			sons = sons[:len(sons)-1]
			free[parent] += size
			sons[parent]--
		}

		return false
	}

	return place(1)
}
