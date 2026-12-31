#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    cout << (size * size + 1) / 2 << '\n';

    for (int64_t row = 0; row < size; row++) {
        string line;

        for (int64_t column = 0; column < size; column++) {
            line += (row + column) % 2 == 0 ? 'C' : '.';
        }

        cout << line << '\n';
    }
}
