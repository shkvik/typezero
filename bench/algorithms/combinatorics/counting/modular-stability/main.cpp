#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t limit, taken;
    cin >> limit >> taken;
    Factorials factorials(limit, modulo);
    int64_t answer = 0;

    for (int64_t least = 1; least <= limit; least++) {
        answer += factorials.choose(limit / least - 1, taken - 1);
    }

    cout << answer % modulo << '\n';
}
