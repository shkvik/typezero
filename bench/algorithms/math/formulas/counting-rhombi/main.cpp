#include "../../../shared/shared.hpp"

using namespace std;

int64_t diagonals(int64_t size) {
    int64_t count = 0;

    for (int64_t length = 2; length <= size; length += 2) {
        count += size - length + 1;
    }

    return count;
}

int main() {
    int64_t width, height;
    cin >> width >> height;
    cout << diagonals(width) * diagonals(height) << '\n';
}
