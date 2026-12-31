#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> largest(size + 1, 1);

    for (int64_t divisor = 1; divisor <= size; divisor++) {
        for (int64_t multiple = 2 * divisor; multiple <= size; multiple += divisor) {
            largest[multiple] = divisor;
        }
    }

    ranges::sort(largest);

    for (int64_t index = 2; index <= size; index++) {
        cout << largest[index] << ' ';
    }
}
