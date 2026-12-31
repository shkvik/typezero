#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t far = 1'000'000'000'000;
constexpr int64_t levels = 41;

using Costs = vector<vector<int64_t>>;

Costs product(const Costs& one, const Costs& other) {
    Costs result(levels, vector<int64_t>(levels, ::far));

    for (int64_t from = 0; from < levels; from++) {
        for (int64_t middle = 0; middle < levels; middle++) {
            int64_t start = one[from][middle];

            for (int64_t to = 0; start < ::far && to < levels; to++) {
                result[from][to] = min(result[from][to], start + other[middle][to]);
            }
        }
    }

    return result;
}

// The least price of a line of brackets that goes from one level to another.
Costs periodOf(const vector<int64_t>& opened, const vector<int64_t>& closed) {
    Costs result;

    for (int64_t from = 0; from < levels; from++) {
        vector<int64_t> costs(levels + opened.size() + 1, ::far);
        costs[from] = 0;

        for (size_t place = 0; place < opened.size(); place++) {
            vector<int64_t> later(costs.size(), ::far);

            for (size_t level = 0; level < costs.size(); level++) {
                if (level + 1 < later.size()) {
                    later[level + 1] = min(later[level + 1], costs[level] + opened[place]);
                }
                if (level > 0) {
                    later[level - 1] = min(later[level - 1], costs[level] + closed[place]);
                }
            }

            costs = later;
        }

        costs.resize(levels);
        result.push_back(costs);
    }

    return result;
}

int main() {
    int64_t size, repeats;
    cin >> size >> repeats;
    vector<int64_t> opened = readInts(size);
    vector<int64_t> closed = readInts(size);
    Costs square = periodOf(opened, closed);
    Costs result(levels, vector<int64_t>(levels, ::far));

    for (int64_t level = 0; level < levels; level++) {
        result[level][level] = 0;
    }

    for (int64_t rest = repeats; rest > 0; rest /= 2) {
        if (rest % 2 == 1) {
            result = product(result, square);
        }

        square = product(square, square);
    }

    cout << result[0][0] << '\n';
}
