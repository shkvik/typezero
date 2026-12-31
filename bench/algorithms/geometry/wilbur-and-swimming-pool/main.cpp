#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    set<int64_t> xs;
    set<int64_t> ys;

    for (int64_t index = 0; index < size; index++) {
        int64_t x, y;
        cin >> x >> y;
        xs.insert(x);
        ys.insert(y);
    }

    bool isKnown = xs.size() == 2 && ys.size() == 2;
    cout << (isKnown ? (*xs.rbegin() - *xs.begin()) * (*ys.rbegin() - *ys.begin()) : -1) << '\n';
}
