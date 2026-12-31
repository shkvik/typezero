#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t needed, speed, length;
    cin >> needed >> speed >> length;
    cout << ((needed - speed) * length + speed - 1) / speed << '\n';
}
