#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t segments, least, length;
    cin >> segments >> least >> length;
    Factorials factorials(2 * segments + 1, modulo);
    vector<int64_t> shares;

    for (int64_t exponent = 0; exponent <= segments; exponent++) {
        int64_t whole = factorials.choose(2 * exponent, exponent) * (2 * exponent + 1) % modulo;
        shares.push_back(power(whole, modulo - 2, modulo) * power(2, exponent, modulo) % modulo);
    }

    int64_t answer = 0;

    for (int64_t covering = least; covering <= segments; covering++) {
        int64_t own = 0;

        for (int64_t more = 0; covering + more <= segments; more++) {
            int64_t part = factorials.choose(segments - covering, more) * shares[covering + more] % modulo;
            own += more % 2 == 0 ? part : modulo - part;
        }

        answer = (answer + own % modulo * factorials.choose(segments, covering)) % modulo;
    }

    cout << answer * (length % modulo) % modulo << '\n';
}
