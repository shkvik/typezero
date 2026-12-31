#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int64_t withPrefix(const Factorials& factorials, int64_t rest, int64_t actions) {
    int64_t total = 0;
    int64_t upper = min<int64_t>(rest, 1);
    int64_t lower = 0;
    int64_t bound = -1;

    for (int64_t mins = 0; mins <= actions; mins++) {
        int64_t least = max<int64_t>(0, 2 * mins - actions);

        if (least >= rest) {
            break;
        }

        while (bound < least - 1) {
            bound++;
            lower = (lower + factorials.choose(mins, bound)) % modulo;
        }

        total = (total + upper - lower + modulo) % modulo;
        upper = (2 * upper - factorials.choose(mins, rest - 1) + modulo) % modulo;
        lower = (2 * lower - factorials.choose(mins, bound) + modulo) % modulo;
    }

    return total;
}

int main() {
    int64_t half, actions;
    cin >> half >> actions;
    int64_t rest = half - actions;
    Factorials factorials(half + 1, modulo);
    int64_t withoutPrefix = actions < rest ? 0 : factorials.choose((actions - rest) / 2 + rest, rest);
    cout << (withPrefix(factorials, rest, actions) + withoutPrefix) % modulo << '\n';
}
