#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length, letter, copied;
    cin >> length >> letter >> copied;
    vector<int64_t> best = {0, letter};

    for (int64_t size = 2; size <= length; size++) {
        best.push_back(min(best[size - 1] + letter, best[(size + 1) / 2] + copied + size % 2 * letter));
    }

    cout << best[length] << '\n';
}
