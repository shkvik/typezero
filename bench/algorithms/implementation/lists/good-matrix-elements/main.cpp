#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    int64_t middle = size / 2;
    int64_t sum = 0;

    for (int64_t row = 0; row < size; row++) {
        for (int64_t column = 0; column < size; column++) {
            int64_t value;
            cin >> value;

            if (row == column || row + column == size - 1 || row == middle || column == middle) {
                sum += value;
            }
        }
    }

    cout << sum << '\n';
}
