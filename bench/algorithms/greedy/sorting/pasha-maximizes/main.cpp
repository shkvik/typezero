#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string digits;
    size_t left;
    cin >> digits >> left;

    for (auto place = digits.begin(); place != digits.end(); place++) {
        auto last = place + min<size_t>(digits.end() - place, left + 1);
        auto best = max_element(place, last);
        left -= best - place;
        rotate(place, best, best + 1);
    }

    cout << digits << '\n';
}
