#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t most;
    cin >> most;
    int64_t triangles = 0;

    for (int64_t a = 1; a <= most; a++) {
        for (int64_t b = a; b <= most; b++) {
            int64_t c = a ^ b;

            if (c >= b && c <= most && a + b > c) {
                triangles++;
            }
        }
    }

    cout << triangles << '\n';
}
