#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, divisor, step, split;
    cin >> left >> divisor >> step >> split;
    int64_t spent = 0;

    while (left > 1) {
        if (divisor == 1 || left < divisor) {
            spent += (left - 1) * step;
            break;
        }

        int64_t rest = left % divisor;
        int64_t quotient = left / divisor;
        spent += rest * step + min(split, (left - rest - quotient) * step);
        left = quotient;
    }

    cout << spent << '\n';
}
