#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string number;
    cin >> number;
    int64_t index = 0;

    for (char digit : number) {
        index = index * 2 + (digit == '4' ? 1 : 2);
    }

    cout << index << '\n';
}
