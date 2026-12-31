#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t h, m, s, one, other;
    cin >> h >> m >> s >> one >> other;
    one = one % 12 * 3600;
    other = other % 12 * 3600;
    int64_t between = 0;

    for (int64_t hand : {h % 12 * 3600 + m * 60 + s, m * 720 + s * 12, s * 720}) {
        between += min(one, other) < hand && hand < max(one, other) ? 1 : 0;
    }

    cout << (between % 3 == 0 ? "YES" : "NO") << '\n';
}
