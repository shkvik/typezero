#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t sum;
    cin >> sum;
    int64_t rest = sum - 10;
    cout << (rest == 10 ? 15 : rest >= 1 && rest <= 11 ? 4 : 0) << '\n';
}
