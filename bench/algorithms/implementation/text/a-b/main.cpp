#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t a, b;
        char plus;
        cin >> a >> plus >> b;
        cout << a + b << '\n';
    }
}
