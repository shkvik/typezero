#include "../../../shared/shared.hpp"

using namespace std;

int64_t withoutZeros(int64_t value) {
    string digits = to_string(value);
    erase(digits, '0');

    return stoll(digits);
}

int main() {
    int64_t first, second;
    cin >> first >> second;
    bool isSame = withoutZeros(first) + withoutZeros(second) == withoutZeros(first + second);
    cout << (isSame ? "YES" : "NO") << '\n';
}
