#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t most = 1'000'000'000'000'000'000;

int main() {
    int64_t base;
    string text;
    cin >> base >> text;
    vector<int64_t> best(text.size() + 1, -1);
    best[0] = 0;

    for (int64_t end = 1; end <= ssize(text); end++) {
        for (int64_t start = max<int64_t>(0, end - 10); start < end; start++) {
            string piece = text.substr(start, end - start);
            int64_t digit = stoll(piece);

            if (best[start] < 0 || digit >= base || (piece.size() > 1 && piece[0] == '0')) {
                continue;
            }
            if (best[start] > (most - digit) / base) {
                continue;
            }

            int64_t value = best[start] * base + digit;

            if (best[end] < 0 || value < best[end]) {
                best[end] = value;
            }
        }
    }

    cout << best.back() << '\n';
}
