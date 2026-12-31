#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;
    int64_t sum = 0;

    for (int64_t row = 1; sum < number; row++) {
        sum += row;
    }

    cout << (sum == number ? "YES" : "NO") << '\n';
}
