#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t place;
    cin >> place;
    string digits;

    for (int number = 1; number <= 3000; number++) {
        digits += to_string(number);
    }

    cout << digits[place - 1] << '\n';
}
