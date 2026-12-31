#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    cout << size;

    for (int64_t number = 1; number < size; number++) {
        cout << ' ' << number;
    }

    cout << '\n';
}
