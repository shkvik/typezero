#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'009;

int main() {
    int64_t questions, rightCount, row;
    cin >> questions >> rightCount >> row;
    int64_t wrong = questions - rightCount;
    int64_t doubled = max<int64_t>(0, questions / row - wrong);
    int64_t start = row * (power(2, doubled + 1, modulo) + modulo - 2);
    cout << (start + rightCount - doubled * row) % modulo << '\n';
}
