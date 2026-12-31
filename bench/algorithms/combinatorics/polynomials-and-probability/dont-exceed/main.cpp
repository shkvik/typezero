#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;
constexpr int64_t unit = 1'000'000;

int64_t readMicros() {
    string text;
    cin >> text;
    size_t dot = min(text.find('.'), text.size());
    string part = dot < text.size() ? text.substr(dot + 1) : "";
    part.resize(6, '0');

    return stoll(text.substr(0, dot) + part);
}

vector<int64_t> primitive(const vector<int64_t>& poly, const vector<int64_t>& inverses) {
    vector<int64_t> result = {0};

    for (size_t degree = 0; degree < poly.size(); degree++) {
        result.push_back(poly[degree] * inverses[degree + 1] % modulo);
    }

    return result;
}

int64_t valueAt(const vector<int64_t>& poly, int64_t place) {
    int64_t value = 0;

    for (size_t degree = poly.size(); degree > 0; degree--) {
        value = (value * place + poly[degree - 1]) % modulo;
    }

    return value;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> limits;
    set<int64_t> different = {0};

    for (int64_t index = 0; index < size; index++) {
        limits.push_back(readMicros());
        different.insert(limits.back() % unit);
    }

    vector<int64_t> offsets(different.begin(), different.end());
    int64_t parts = offsets.size();
    int64_t segments = size * parts;
    vector<int64_t> inverses = {0};

    for (int64_t index = 1; index <= size + 2; index++) {
        inverses.push_back(power(index, modulo - 2, modulo));
    }

    int64_t share = power(unit, modulo - 2, modulo);
    auto start = [&](int64_t index) {
        return index / parts * unit + offsets[index % parts];
    };

    auto width = [&](int64_t index) {
        return (start(index + 1) - start(index)) * share % modulo;
    };

    // The density of the sum is a polynomial on each of the segments.
    vector<vector<int64_t>> density(segments);

    for (int64_t index = 0; index < parts; index++) {
        if (start(index + 1) <= limits[0]) {
            density[index] = {1};
        }
    }

    for (int64_t step = 1; step < size; step++) {
        vector<vector<int64_t>> sums;
        vector<int64_t> wholes;

        for (int64_t index = 0; index < segments; index++) {
            sums.push_back(primitive(density[index], inverses));
            wholes.push_back(valueAt(sums[index], width(index)));
        }

        for (int64_t index = 0; index < segments; index++) {
            density[index].clear();

            if (start(index + 1) > limits[step]) {
                continue;
            }

            vector<int64_t> result = sums[index];

            if (index >= parts) {
                const vector<int64_t>& before = sums[index - parts];
                result.resize(max(result.size(), before.size()));

                for (size_t degree = 0; degree < before.size(); degree++) {
                    result[degree] = (result[degree] + modulo - before[degree]) % modulo;
                }
            }

            for (int64_t other = max<int64_t>(0, index - parts); other < index; other++) {
                result[0] = (result[0] + wholes[other]) % modulo;
            }

            density[index] = result;
        }
    }

    int64_t total = 0;

    for (int64_t index = 0; index < segments; index++) {
        total += valueAt(primitive(density[index], inverses), width(index));
    }

    cout << total % modulo << '\n';
}
