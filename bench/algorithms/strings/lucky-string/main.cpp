#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;

    for (int64_t index = 0; index < size; index++) {
        cout << "abcd"[index % 4];
    }

    cout << '\n';
}
