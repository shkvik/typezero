#include "../../../shared/shared.hpp"

using namespace std;

int64_t largest(int64_t first, int64_t second, int64_t cuts) {
    int64_t along = min(cuts, first - 1);
    int64_t rest = cuts - along;

    return rest > second - 1 ? -1 : first / (along + 1) * (second / (rest + 1));
}

int main() {
    int64_t rows, columns, cuts;
    cin >> rows >> columns >> cuts;
    cout << max(largest(rows, columns, cuts), largest(columns, rows, cuts)) << '\n';
}
