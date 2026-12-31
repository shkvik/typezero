#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> strengths = readInts(size);
    sort(strengths.begin(), strengths.end());
    int64_t piles = 1;

    for (int64_t index = 0; index < size; index++) {
        int64_t height = strengths[index] + 1;
        piles = max(piles, (index + height) / height);
    }

    cout << piles << '\n';
}
