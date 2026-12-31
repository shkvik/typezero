#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 10007;

using Series = vector<int64_t>;

Series product(const Series& one, const Series& other) {
    Series result(one.size() + other.size() - 1);

    for (size_t i = 0; i < one.size(); i++) {
        if (one[i] == 0) {
            continue;
        }

        for (size_t j = 0; j < other.size(); j++) {
            result[i + j] = (result[i + j] + one[i] * other[j]) % modulo;
        }
    }

    return result;
}

vector<Series> powersOf(int64_t loops, int64_t most) {
    vector<Series> list = {{1}};

    for (int64_t step = 0; step < most; step++) {
        list.push_back(product(list.back(), {1, modulo - loops}));
    }

    return list;
}

Series halfOf(const Series& series, size_t from) {
    Series result;

    for (size_t index = from; index < series.size(); index += 2) {
        result.push_back(series[index]);
    }

    return result;
}

int64_t coefficient(Series top, Series bottom, int64_t place) {
    for (int64_t rest = place; rest > 0; rest /= 2) {
        Series turned = bottom;

        for (size_t index = 1; index < turned.size(); index += 2) {
            turned[index] = (modulo - turned[index]) % modulo;
        }

        top = halfOf(product(top, turned), rest % 2);
        bottom = halfOf(product(bottom, turned), 0);
    }

    return at(top, 0) * power(bottom[0], modulo - 2, modulo) % modulo;
}

int64_t palindromes(const vector<int64_t>& counts, int64_t place, bool hasEnd) {
    int64_t size = ssize(counts) - 1;
    vector<Series> reds = powersOf(24, size);
    vector<Series> greens = powersOf(25, size / 2 + 1);
    Series over(2 * size + 5);

    for (int64_t red = 0; red < size; red++) {
        int64_t count = counts[red] % modulo;
        int64_t green = (size - red + 1) / 2;

        if (count == 0) {
            continue;
        }

        Series rest = product(reds[size - red], greens[size / 2 + 1 - green]);

        for (size_t index = 0; index < rest.size(); index++) {
            over[red + green + index] = (over[red + green + index] + rest[index] * count) % modulo;
        }
    }

    Series under = product(reds[size], greens[size / 2 + 1]);

    if (hasEnd) {
        under = product(under, {1, modulo - 26});
    }

    return coefficient(over, under, place);
}

int main() {
    string text;
    int64_t added;
    cin >> text >> added;
    int64_t size = text.size();
    int64_t length = size + added;
    vector<vector<Series>> paths(size, vector<Series>(size, Series(size + 1)));
    vector<int64_t> ends(size + 1);
    vector<int64_t> pairs(size + 1);
    paths[0][size - 1][0] = 1;

    for (int64_t span = size - 1; span >= 0; span--) {
        for (int64_t left = 0; left + span < size; left++) {
            int64_t right = left + span;

            for (int64_t red = 0; red < size; red++) {
                int64_t count = paths[left][right][red] % modulo;

                if (count == 0) {
                    continue;
                }
                if (text[left] != text[right]) {
                    paths[left + 1][right][red + 1] += count;
                    paths[left][right - 1][red + 1] += count;
                } else if (span > 1) {
                    paths[left + 1][right - 1][red] += count;
                } else {
                    ends[red] += count;
                    pairs[red] += span * count;
                }
            }
        }
    }

    int64_t answer = palindromes(ends, (length + 1) / 2, true);

    if (length % 2 == 1) {
        answer = (answer - palindromes(pairs, (length + 1) / 2, false) + modulo) % modulo;
    }

    cout << answer << '\n';
}
