#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t toys, sum;
    cin >> toys >> sum;
    int64_t low = max<int64_t>(1, sum - toys);
    int64_t high = (sum - 1) / 2;
    cout << max<int64_t>(0, high - low + 1) << '\n';
}
