#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string number;
    int64_t wanted;
    cin >> number >> wanted;
    int64_t zeroes = 0;
    int64_t removed = 0;

    for (int64_t place = ssize(number) - 1; place >= 0 && zeroes < wanted; place--) {
        (number[place] == '0' ? zeroes : removed)++;
    }

    cout << (zeroes == wanted ? removed : ssize(number) - 1) << '\n';
}
