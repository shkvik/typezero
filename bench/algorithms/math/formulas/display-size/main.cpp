#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t pixels;
    cin >> pixels;
    int64_t rows = 1;

    for (int64_t size = 1; size * size <= pixels; size++) {
        if (pixels % size == 0) {
            rows = size;
        }
    }

    cout << rows << ' ' << pixels / rows << '\n';
}
