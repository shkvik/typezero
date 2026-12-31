#include "../../../shared/shared.hpp"

using namespace std;

bool isLucky(const string& digits, int64_t wanted) {
    int64_t sum = 0;
    int64_t parts = 0;

    for (char digit : digits) {
        sum += digit - '0';

        if (sum == wanted) {
            sum = 0;
            parts++;
        } else if (sum > wanted) {
            return false;
        }
    }

    return sum == 0 && parts >= 2;
}

int main() {
    int64_t size;
    string digits;
    cin >> size >> digits;
    bool isFound = false;

    for (int64_t wanted = 0; wanted <= 900; wanted++) {
        isFound |= isLucky(digits, wanted);
    }

    cout << (isFound ? "YES" : "NO") << '\n';
}
