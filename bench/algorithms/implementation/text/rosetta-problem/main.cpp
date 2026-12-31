#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;
    int64_t ones = 0;

    for (int64_t rest = number; rest > 0; rest /= 8) {
        ones += rest % 8 == 1 ? 1 : 0;
    }

    cout << ones << '\n';
}
