package solution

func countStrings(length int, operations [][]string) int {
	ways := map[string]int{"a": 1}
	total := 0

	for size := 1; size < length; size++ {
		next := map[string]int{}

		for _, operation := range operations {
			first := operation[0][:1]
			next[first] += ways[operation[1]]
		}

		ways = next
	}

	for _, count := range ways {
		total += count
	}

	return total
}
