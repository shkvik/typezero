#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t restaurants, gap, a, b;
    cin >> restaurants >> gap >> a >> b;
    int64_t circle = restaurants * gap;
    int64_t fewest = INT64_MAX;
    int64_t most = 0;

    for (int64_t shift : {a + b, a - b, b - a, -a - b}) {
        for (int64_t index = 0; index <= restaurants; index++) {
            int64_t step = shift + index * gap;

            if (step > 0) {
                int64_t stops = circle / gcd(step, circle);
                fewest = min(fewest, stops);
                most = max(most, stops);
            }
        }
    }

    cout << fewest << ' ' << most << '\n';
}
