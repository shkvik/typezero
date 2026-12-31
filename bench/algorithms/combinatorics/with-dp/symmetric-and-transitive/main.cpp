#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> row = {1};

    for (int64_t step = 0; step < size; step++) {
        vector<int64_t> longer = {row.back()};

        for (int64_t own : row) {
            longer.push_back((longer.back() + own) % modulo);
        }

        row = longer;
    }

    cout << (row.back() - row[0] + modulo) % modulo << '\n';
}
