#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    const vector<string> friends = {"Sheldon", "Leonard", "Penny", "Rajesh", "Howard"};
    int64_t left;
    cin >> left;
    left--;
    int64_t copies = 1;

    while (left >= copies * 5) {
        left -= copies * 5;
        copies *= 2;
    }

    cout << friends[left / copies] << '\n';
}
