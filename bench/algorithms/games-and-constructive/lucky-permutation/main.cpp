#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;

    if (size % 4 > 1) {
        cout << "-1\n";

        return 0;
    }

    vector<int64_t> lucky(size + 1);
    lucky[(size + 1) / 2] = (size + 1) / 2;

    for (int64_t place = 1; place < size / 2; place += 2) {
        lucky[place] = place + 1;
        lucky[place + 1] = size - place + 1;
        lucky[size - place + 1] = size - place;
        lucky[size - place] = place;
    }

    for (int64_t place = 1; place <= size; place++) {
        cout << lucky[place] << ' ';
    }
}
