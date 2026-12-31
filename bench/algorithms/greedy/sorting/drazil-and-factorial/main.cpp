#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    const vector<string> parts = {"", "", "2", "3", "322", "5", "53", "7", "7222", "7332"};
    int64_t size;
    string number;
    cin >> size >> number;
    string digits;

    for (char digit : number) {
        digits += parts[digit - '0'];
    }

    sort(digits.rbegin(), digits.rend());
    cout << digits << '\n';
}
