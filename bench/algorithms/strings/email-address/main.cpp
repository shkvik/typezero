#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    string address(1, text[0]);
    bool hasAt = false;

    for (size_t place = 1; place < text.size();) {
        bool isInside = place + 1 < text.size();

        if (isInside && place + 3 < text.size() && text.compare(place, 3, "dot") == 0) {
            address += '.';
            place += 3;
        } else if (!hasAt && place + 2 < text.size() && text.compare(place, 2, "at") == 0) {
            address += '@';
            hasAt = true;
            place += 2;
        } else {
            address += text[place++];
        }
    }

    cout << address << '\n';
}
