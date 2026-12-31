#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> first = readInts(size);
    vector<int64_t> second = readInts(size);
    int64_t better = 0;
    int64_t worse = 0;

    for (int64_t index = 0; index < size; index++) {
        better += first[index] > second[index] ? 1 : 0;
        worse += first[index] < second[index] ? 1 : 0;
    }

    cout << (better > 0 ? worse / better + 1 : -1) << '\n';
}
