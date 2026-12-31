#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    int64_t last = -1;
    int64_t ways = 0;

    for (int64_t index = 0; index < size; index++) {
        int64_t nut;
        cin >> nut;

        if (nut == 1) {
            ways = last < 0 ? 1 : ways * (index - last);
            last = index;
        }
    }

    cout << ways << '\n';
}
