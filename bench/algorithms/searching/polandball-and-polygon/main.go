package solution

func countSections(count int, step int) []int {
	shift := min(step, count-step)
	sums := make([]int, count+1)
	answers := []int{}
	sections := 1
	from := 1

	add := func(place int) {
		for at := place; at <= count; at += at & -at {
			sums[at]++
		}
	}

	upTo := func(place int) int {
		total := 0

		for at := place; at > 0; at -= at & -at {
			total += sums[at]
		}

		return total
	}

	for index := 0; index < count; index++ {
		to := from + shift
		crossed := 0

		if to > count {
			to -= count
			crossed = upTo(count) - upTo(from) + upTo(to-1)
		} else {
			crossed = upTo(to-1) - upTo(from)
		}

		sections += crossed + 1
		answers = append(answers, sections)
		add(from)
		add(to)
		from = to
	}

	return answers
}
