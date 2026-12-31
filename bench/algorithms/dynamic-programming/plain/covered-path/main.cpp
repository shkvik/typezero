#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t start, last, seconds, change;
    cin >> start >> last >> seconds >> change;
    int64_t path = 0;

    for (int64_t second = 0; second < seconds; second++) {
        path += min(start + second * change, last + (seconds - 1 - second) * change);
    }

    cout << path << '\n';
}
