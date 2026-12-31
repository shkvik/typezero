#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number, limit;
    cin >> number >> limit;
    int64_t divisor = 1;

    while (divisor <= limit && number % divisor == divisor - 1) {
        divisor++;
    }

    cout << (divisor > limit ? "Yes" : "No") << '\n';
}
