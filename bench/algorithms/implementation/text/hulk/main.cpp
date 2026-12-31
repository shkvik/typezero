#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;

    for (int64_t index = 0; index < size; index++) {
        cout << (index == 0 ? "" : " that ") << (index % 2 == 0 ? "I hate" : "I love");
    }

    cout << " it\n";
}
