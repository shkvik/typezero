#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, value;
    cin >> size >> value;
    int64_t cells = 0;

    for (int64_t row = 1; row <= size; row++) {
        cells += value % row == 0 && value / row <= size ? 1 : 0;
    }

    cout << cells << '\n';
}
