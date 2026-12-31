#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t sum;
    cin >> sum;
    vector<int64_t> found;

    for (int64_t number = max<int64_t>(1, sum - 100); number <= sum; number++) {
        int64_t own = number;

        for (int64_t rest = number; rest > 0; rest /= 10) {
            own += rest % 10;
        }
        if (own == sum) {
            found.push_back(number);
        }
    }

    cout << found.size() << '\n';

    for (int64_t number : found) {
        cout << number << '\n';
    }
}
