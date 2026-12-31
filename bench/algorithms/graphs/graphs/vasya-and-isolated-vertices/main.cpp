#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t vertices, edges;
    cin >> vertices >> edges;
    int64_t busy = 0;

    while (busy * (busy - 1) / 2 < edges) {
        busy++;
    }

    cout << max<int64_t>(0, vertices - 2 * edges) << ' ' << vertices - busy << '\n';
}
