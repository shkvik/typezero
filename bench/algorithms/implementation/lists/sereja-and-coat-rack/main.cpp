#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count, fine, guests;
    cin >> count >> fine;
    vector<int64_t> hooks = readInts(count);
    cin >> guests;
    sort(hooks.begin(), hooks.end());
    int64_t paid = accumulate(hooks.begin(), hooks.begin() + min(guests, count), int64_t(0));
    cout << paid - max<int64_t>(0, guests - count) * fine << '\n';
}
