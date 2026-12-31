#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;
    unordered_set<int64_t> triangular;

    for (int64_t row = 1; row * (row + 1) / 2 < number; row++) {
        triangular.insert(row * (row + 1) / 2);
    }

    bool isFunky = ranges::any_of(triangular, [&](int64_t one) { return triangular.contains(number - one); });
    cout << (isFunky ? "YES" : "NO") << '\n';
}
