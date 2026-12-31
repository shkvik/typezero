// Power series modulo a prime below 2^30, multiplied by the number theoretic transform.
#pragma once

#include "shared.hpp"

class Series {
    using Values = std::vector<int64_t>;

    // The numbers of the transform are kept times 2^30, so a product needs no division (Montgomery).
    static constexpr int64_t bits = 30;
    static constexpr int64_t mask = (1 << bits) - 1;

    int64_t modulo;
    int64_t factor;
    Values roots;
    Values inverses = {0, 1};

    int64_t unit() const {
        return (1 << bits) % modulo;
    }

    int64_t inverseOf(int64_t value) const {
        return ::power(value, modulo - 2, modulo);
    }

    int64_t times(int64_t a, int64_t b) const {
        int64_t whole = a * b;
        int64_t part = (whole & mask) * factor & mask;
        int64_t result = (whole + part * modulo) >> bits;

        return result >= modulo ? result - modulo : result;
    }

    Values padded(const Values& series, size_t size, size_t whole) const {
        Values result(series.begin(), series.begin() + std::min(size, series.size()));

        result.resize(whole);

        return result;
    }

    Values derivative(const Values& series) const {
        Values result(series.size());

        for (size_t index = 1; index < series.size(); index++) {
            result[index - 1] = series[index] * int64_t(index) % modulo;
        }

        return result;
    }

    Values integral(const Values& series) const {
        Values result(series.size());

        for (size_t index = 1; index < series.size(); index++) {
            result[index] = series[index - 1] * inverses[index] % modulo;
        }

        return result;
    }

    void forward(Values& values) const {
        for (size_t half = values.size() / 2; half >= 1; half /= 2) {
            for (size_t start = 0; start < values.size(); start += 2 * half) {
                for (size_t index = start; index < start + half; index++) {
                    int64_t a = values[index];
                    int64_t b = values[index + half];
                    int64_t sum = a + b;

                    values[index] = sum >= modulo ? sum - modulo : sum;
                    values[index + half] = times(a - b + modulo, roots[half + index - start]);
                }
            }
        }
    }

public:
    // The size is a power of two, at least twice the length of the longest product.
    Series(size_t size, int64_t modulo) : modulo(modulo), roots(size) {
        int64_t inverse = 1;

        for (int round = 0; round < 5; round++) {
            inverse = inverse * ((2 - modulo * inverse) & mask) & mask;
        }

        factor = -inverse & mask;

        int64_t base = 2;

        while (::power(base, (modulo - 1) / 2, modulo) == 1) {
            base++;
        }

        for (size_t half = 1; half < size; half *= 2) {
            int64_t step = ::power(base, (modulo - 1) / int64_t(2 * half), modulo);
            int64_t root = unit();

            for (size_t index = 0; index < half; index++) {
                roots[half + index] = root;
                root = root * step % modulo;
            }
        }

        for (int64_t index = 2; index <= int64_t(size); index++) {
            inverses.push_back((modulo - modulo / index) * inverses[modulo % index] % modulo);
        }
    }

    Values product(const Values& one, const Values& other, size_t size) const {
        Values first = padded(one, size, 2 * size);
        Values second = padded(other, size, 2 * size);

        forward(first);
        forward(second);

        for (size_t index = 0; index < first.size(); index++) {
            first[index] = times(first[index], second[index]);
        }

        restore(first);
        first.resize(size);

        return first;
    }

    Values inverse(const Values& series, size_t size) const {
        int64_t square = unit() * unit() % modulo;
        int64_t two = 2 * inverseOf(unit()) % modulo;
        Values result = {inverseOf(series[0])};

        for (size_t known = 1; known < size; known *= 2) {
            Values own = padded(series, 2 * known, 4 * known);
            Values next = padded(result, known, 4 * known);

            forward(own);
            forward(next);

            for (size_t index = 0; index < own.size(); index++) {
                int64_t left = two - times(own[index], next[index]);

                next[index] = times(times(next[index], square), left < 0 ? left + modulo : left);
            }

            restore(next);
            next.resize(2 * known);
            result = next;
        }

        return result;
    }

    Values exponent(const Values& series, size_t size) const {
        Values result = {1};

        for (size_t known = 2; known <= size; known *= 2) {
            Values log = integral(product(derivative(result), inverse(result, known), known));
            Values change = padded(series, known, known);

            for (size_t index = 0; index < known; index++) {
                change[index] -= log[index];

                if (change[index] < 0) {
                    change[index] += modulo;
                }
            }

            change[0] = 1;
            result = product(result, change, known);
        }

        return result;
    }

    Values logarithm(const Values& series, size_t size) const {
        return integral(product(derivative(series), inverse(series, size), size));
    }

    Values power(const Values& series, int64_t exponentOf, size_t size) const {
        return exponent(scaled(logarithm(series, size), exponentOf), size);
    }

    Values scaled(Values series, int64_t scale) const {
        int64_t near = (scale % modulo + modulo) % modulo;

        for (int64_t& value : series) {
            value = value * near % modulo;
        }

        return series;
    }

    Values sum(Values one, const Values& other) const {
        for (size_t index = 0; index < one.size(); index++) {
            one[index] = (one[index] + other[index]) % modulo;
        }

        return one;
    }

    // One minus the series.
    Values fromOne(Values series) const {
        for (int64_t& value : series) {
            value = (modulo - value) % modulo;
        }

        series[0] = (series[0] + 1) % modulo;

        return series;
    }

    // The transform of a series, for products that are added up before going back.
    Values spectrum(const Values& series, size_t size) const {
        Values result = padded(series, size, size);

        forward(result);

        return result;
    }

    Values joined(Values one, const Values& other) const {
        for (size_t index = 0; index < one.size(); index++) {
            one[index] = times(one[index], other[index]);
        }

        return one;
    }

    // Turns a product of transforms back into a series.
    void restore(Values& values) const {
        for (size_t half = 1; half < values.size(); half *= 2) {
            for (size_t start = 0; start < values.size(); start += 2 * half) {
                for (size_t index = start; index < start + half; index++) {
                    int64_t a = values[index];
                    int64_t b = times(values[index + half], roots[half + index - start]);
                    int64_t sum = a + b;
                    int64_t left = a - b;

                    values[index] = sum >= modulo ? sum - modulo : sum;
                    values[index + half] = left < 0 ? left + modulo : left;
                }
            }
        }

        int64_t share = unit() * unit() % modulo * inverseOf(values.size()) % modulo;

        std::reverse(values.begin() + 1, values.end());

        for (int64_t& value : values) {
            value = times(value, share);
        }
    }
};
