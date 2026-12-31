#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    constexpr int64_t modulo = 1'000'000'007;
    int64_t limit, divisor;
    cin >> limit >> divisor;
    int64_t rests = divisor * (divisor - 1) / 2 % modulo;
    int64_t factors = limit * (limit + 1) / 2 % modulo;
    cout << rests * ((factors * divisor + limit) % modulo) % modulo << '\n';
}
