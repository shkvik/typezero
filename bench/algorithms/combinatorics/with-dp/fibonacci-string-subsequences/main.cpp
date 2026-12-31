#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The ways to find each part of the text in a string, and in how many ways a string can be taken at all.
struct Counts {
    vector<vector<int64_t>> cells;
    int64_t ways;

    Counts(size_t size, int64_t ways) : cells(size, vector<int64_t>(size)), ways(ways) {}
};

Counts single(const string& text, char digit) {
    Counts result(text.size(), 2);

    for (size_t place = 0; place < text.size(); place++) {
        result.cells[place][place] = text[place] == digit ? 1 : 0;
    }

    return result;
}

Counts joined(const Counts& one, const Counts& other) {
    size_t size = one.cells.size();
    Counts result(size, one.ways * other.ways % modulo);

    for (size_t from = 0; from < size; from++) {
        for (size_t to = from; to < size; to++) {
            int64_t after = to == size - 1 ? other.ways : 1;
            int64_t before = from == 0 ? one.ways : 1;
            int64_t sum = (one.cells[from][to] * after + other.cells[from][to] * before) % modulo;

            for (size_t middle = from; middle < to; middle++) {
                sum += one.cells[from][middle] * other.cells[middle + 1][to] % modulo;
            }

            result.cells[from][to] = sum % modulo;
        }
    }

    return result;
}

int main() {
    int64_t size, last;
    string text;
    cin >> size >> last >> text;
    Counts now = single(text, '0');
    Counts later = single(text, '1');

    for (int64_t index = 0; index < last; index++) {
        now = exchange(later, joined(later, now));
    }

    cout << now.cells[0][size - 1] << '\n';
}
