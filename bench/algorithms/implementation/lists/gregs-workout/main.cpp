#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    array<int64_t, 3> totals = {};

    for (int64_t index = 0; index < size; index++) {
        int64_t times;
        cin >> times;
        totals[index % 3] += times;
    }

    int64_t most = max_element(totals.begin(), totals.end()) - totals.begin();
    cout << array{"chest", "biceps", "back"}[most] << '\n';
}
