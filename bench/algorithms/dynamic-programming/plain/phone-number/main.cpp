#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string digits;
    cin >> digits;
    vector<int64_t> ways(10, 1);
    bool isOwn = true;

    for (size_t index = 1; index < digits.size(); index++) {
        vector<int64_t> later(10);

        for (int last = 0; last < 10; last++) {
            int sum = digits[index] - '0' + last;
            later[sum / 2] += ways[last];

            if (sum % 2 == 1) {
                later[sum / 2 + 1] += ways[last];
            }
        }

        ways = later;
        isOwn = isOwn && abs(digits[index] - digits[index - 1]) <= 1;
    }

    cout << sumOf(ways) - (isOwn ? 1 : 0) << '\n';
}
