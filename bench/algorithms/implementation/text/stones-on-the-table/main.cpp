#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string stones;
    cin >> size >> stones;
    int64_t taken = 0;

    for (int64_t index = 1; index < size; index++) {
        taken += stones[index] == stones[index - 1] ? 1 : 0;
    }

    cout << taken << '\n';
}
