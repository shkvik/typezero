package solution

import "strconv"

func crossRiver(limit int, weights []int) []int {
	type State struct {
		light, heavy int
		isHere       bool
	}

	const modulo = 1000000007
	allLight, allHeavy := 0, 0

	for _, weight := range weights {
		if weight == 50 {
			allLight++
		} else {
			allHeavy++
		}
	}

	choices := [][]int{{1}}

	for size := 1; size <= len(weights); size++ {
		row := make([]int, size+1)
		row[0], row[size] = 1, 1

		for taken := 1; taken < size; taken++ {
			row[taken] = (choices[size-1][taken] + choices[size-1][taken-1]) % modulo
		}

		choices = append(choices, row)
	}

	keyOf := func(state State) string {
		return strconv.Itoa(state.light) + " " + strconv.Itoa(state.heavy) + " " + strconv.FormatBool(state.isHere)
	}

	queue := []State{{allLight, allHeavy, true}}
	rides := map[string]int{keyOf(queue[0]): 0}
	ways := map[string]int{keyOf(queue[0]): 1}

	for at := 0; at < len(queue); at++ {
		state := queue[at]
		key := keyOf(state)
		ridesHere, waysHere := rides[key], ways[key]
		light, heavy, sign := state.light, state.heavy, -1

		if !state.isHere {
			light, heavy, sign = allLight-state.light, allHeavy-state.heavy, 1
		}

		for first := 0; first <= light; first++ {
			for second := 0; second <= heavy; second++ {
				weight := first*50 + second*100
				if weight == 0 || weight > limit {
					continue
				}

				next := State{state.light + sign*first, state.heavy + sign*second, !state.isHere}
				nextKey := keyOf(next)
				known, isKnown := rides[nextKey]

				if !isKnown {
					rides[nextKey] = ridesHere + 1
					queue = append(queue, next)
				}
				if !isKnown || known == ridesHere+1 {
					boats := choices[light][first] * choices[heavy][second] % modulo
					ways[nextKey] = (ways[nextKey] + waysHere*boats) % modulo
				}
			}
		}
	}

	last := keyOf(State{0, 0, false})
	if _, isKnown := rides[last]; !isKnown {
		return []int{-1, 0}
	}

	return []int{rides[last], ways[last]}
}
