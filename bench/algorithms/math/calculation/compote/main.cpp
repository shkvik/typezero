#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t lemons, apples, pears;
    cin >> lemons >> apples >> pears;
    cout << 7 * min({lemons, apples / 2, pears / 4}) << '\n';
}
