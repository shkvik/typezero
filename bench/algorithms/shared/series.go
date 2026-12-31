package shared

// The numbers of the transform are kept times 2^30, so a product needs no division (Montgomery).
const (
	seriesBits = 30
	seriesMask = 1<<seriesBits - 1
)

// Series are power series modulo a prime below 2^30, multiplied by the number theoretic transform.
type Series struct {
	modulo, factor  int
	roots, inverses []int
}

// NewSeries takes a size that is a power of two, at least twice the length of the longest product.
func NewSeries(size, modulo int) *Series {
	inverse := 1

	for range 5 {
		inverse = inverse * ((2 - modulo*inverse) & seriesMask) & seriesMask
	}

	base := 2

	for Power(base, (modulo-1)/2, modulo) == 1 {
		base++
	}

	roots := make([]int, size)

	for half := 1; half < size; half *= 2 {
		step := Power(base, (modulo-1)/(2*half), modulo)
		root := (1 << seriesBits) % modulo

		for index := range half {
			roots[half+index] = root
			root = root * step % modulo
		}
	}

	inverses := []int{0, 1}

	for index := 2; index <= size; index++ {
		inverses = append(inverses, (modulo-modulo/index)*inverses[modulo%index]%modulo)
	}

	return &Series{modulo, -inverse & seriesMask, roots, inverses}
}

func (s *Series) Product(one, other []int, size int) []int {
	first, second := padded(one, size, 2*size), padded(other, size, 2*size)

	s.forward(first)
	s.forward(second)

	for index, value := range second {
		first[index] = s.times(first[index], value)
	}

	s.Restore(first)

	return first[:size]
}

func (s *Series) Inverse(series []int, size int) []int {
	unit := (1 << seriesBits) % s.modulo
	square := unit * unit % s.modulo
	two := 2 * Power(unit, s.modulo-2, s.modulo) % s.modulo
	result := []int{Power(series[0], s.modulo-2, s.modulo)}

	for known := 1; known < size; known *= 2 {
		own, next := padded(series, 2*known, 4*known), padded(result, known, 4*known)

		s.forward(own)
		s.forward(next)

		for index, value := range own {
			rest := two - s.times(value, next[index])

			if rest < 0 {
				rest += s.modulo
			}

			next[index] = s.times(s.times(next[index], square), rest)
		}

		s.Restore(next)
		result = next[:2*known]
	}

	return result
}

func (s *Series) Exponent(series []int, size int) []int {
	result := []int{1}

	for known := 2; known <= size; known *= 2 {
		slope := s.derivative(result)
		log := s.integral(s.Product(slope, s.Inverse(result, known), known))
		change := padded(series, known, known)

		for index, value := range log {
			change[index] -= value

			if change[index] < 0 {
				change[index] += s.modulo
			}
		}

		change[0] = 1
		result = s.Product(result, change, known)
	}

	return result
}

func (s *Series) Logarithm(series []int, size int) []int {
	return s.integral(s.Product(s.derivative(series), s.Inverse(series, size), size))
}

func (s *Series) Power(series []int, exponent, size int) []int {
	return s.Exponent(s.Scaled(s.Logarithm(series, size), exponent), size)
}

func (s *Series) Scaled(series []int, factor int) []int {
	near := (factor%s.modulo + s.modulo) % s.modulo
	result := make([]int, len(series))

	for index, value := range series {
		result[index] = value * near % s.modulo
	}

	return result
}

func (s *Series) Sum(one, other []int) []int {
	result := make([]int, len(one))

	for index, value := range one {
		result[index] = (value + other[index]) % s.modulo
	}

	return result
}

// FromOne gives one minus the series.
func (s *Series) FromOne(series []int) []int {
	result := make([]int, len(series))

	for index, value := range series {
		result[index] = (s.modulo - value) % s.modulo
	}

	result[0] = (result[0] + 1) % s.modulo

	return result
}

// Spectrum gives the transform of a series, for products that are added up before going back.
func (s *Series) Spectrum(series []int, size int) []int {
	result := padded(series, size, size)

	s.forward(result)

	return result
}

func (s *Series) Joined(one, other []int) []int {
	result := make([]int, len(one))

	for index, value := range one {
		result[index] = s.times(value, other[index])
	}

	return result
}

// Restore turns a product of transforms back into a series.
func (s *Series) Restore(values []int) {
	for half := 1; half < len(values); half *= 2 {
		roots := s.roots[half : 2*half]

		for start := 0; start < len(values); start += 2 * half {
			low, high := values[start:start+half], values[start+half:start+2*half]

			for index, root := range roots {
				a, b := low[index], s.times(high[index], root)
				sum, left := a+b, a-b

				if sum >= s.modulo {
					sum -= s.modulo
				}

				if left < 0 {
					left += s.modulo
				}

				low[index], high[index] = sum, left
			}
		}
	}

	unit := (1 << seriesBits) % s.modulo
	factor := unit * unit % s.modulo * Power(len(values), s.modulo-2, s.modulo) % s.modulo

	for low, high := 1, len(values)-1; low < high; low, high = low+1, high-1 {
		values[low], values[high] = values[high], values[low]
	}

	for index, value := range values {
		values[index] = s.times(value, factor)
	}
}

func (s *Series) forward(values []int) {
	for half := len(values) / 2; half >= 1; half /= 2 {
		roots := s.roots[half : 2*half]

		for start := 0; start < len(values); start += 2 * half {
			low, high := values[start:start+half], values[start+half:start+2*half]

			for index, root := range roots {
				a, b := low[index], high[index]
				sum := a + b

				if sum >= s.modulo {
					sum -= s.modulo
				}

				low[index], high[index] = sum, s.times(a-b+s.modulo, root)
			}
		}
	}
}

func (s *Series) times(a, b int) int {
	whole := a * b
	part := (whole & seriesMask) * s.factor & seriesMask
	result := (whole + part*s.modulo) >> seriesBits

	if result >= s.modulo {
		return result - s.modulo
	}

	return result
}

func padded(series []int, size, whole int) []int {
	result := make([]int, whole)

	copy(result[:size], series)

	return result
}

func (s *Series) derivative(series []int) []int {
	result := make([]int, len(series))

	for index := 1; index < len(series); index++ {
		result[index-1] = series[index] * index % s.modulo
	}

	return result
}

func (s *Series) integral(series []int) []int {
	result := make([]int, len(series))

	for index := 1; index < len(series); index++ {
		result[index] = series[index-1] * s.inverses[index] % s.modulo
	}

	return result
}
