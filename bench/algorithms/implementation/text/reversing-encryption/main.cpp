#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length;
    string letters;
    cin >> length >> letters;

    for (int64_t size = 1; size <= length; size++) {
        if (length % size == 0) {
            reverse(letters.begin(), letters.begin() + size);
        }
    }

    cout << letters << '\n';
}
