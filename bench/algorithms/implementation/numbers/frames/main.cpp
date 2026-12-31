#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, width, first, last;
    cin >> size >> width >> first >> last;
    int64_t rows = (last - 1) / width - (first - 1) / width;
    int64_t left = (first - 1) % width;
    int64_t right = last == size ? width - 1 : (last - 1) % width;
    bool starts = left == 0;
    bool ends = right == width - 1;

    if (rows == 0 || (starts && ends)) {
        cout << 1 << '\n';
    } else {
        cout << (starts || ends || rows == 1 || left == right + 1 ? 2 : 3) << '\n';
    }
}
