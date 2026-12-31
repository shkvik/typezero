#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t yellow, blue, red;
    cin >> yellow >> blue >> red;
    cout << 3 * min({yellow + 1, blue, red - 1}) << '\n';
}
