#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int start, number;
    cin >> start >> number;
    int clicks = 0;

    while (number > start) {
        number = number % 2 == 0 ? number / 2 : number + 1;
        clicks++;
    }

    cout << clicks + start - number << '\n';
}
