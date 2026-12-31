#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t steps;
    cin >> steps;
    int64_t half = steps / 2 + 1;
    cout << (steps % 2 == 0 ? half * half : 2 * half * (half + 1)) << '\n';
}
