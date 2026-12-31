#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    int64_t last = 1;
    bool isUnimodal = true;

    for (int64_t index = 1; index < size; index++) {
        int64_t difference = numbers[index] - numbers[index - 1];
        int64_t sign = difference > 0 ? 1 : difference < 0 ? -1 : 0;
        isUnimodal &= sign <= last;
        last = sign;
    }

    cout << (isUnimodal ? "YES" : "NO") << '\n';
}
