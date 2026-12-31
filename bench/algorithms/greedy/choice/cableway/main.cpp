#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t last = 0;

    for (int64_t color = 0; color < 3; color++) {
        int64_t students;
        cin >> students;

        if (students > 0) {
            last = max(last, 3 * ((students - 1) / 2) + color);
        }
    }

    cout << last + 30 << '\n';
}
