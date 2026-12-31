#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t rating;
        cin >> rating;
        set<int64_t> values = {0};

        for (int64_t people = 1; people * people <= rating; people++) {
            values.insert(people);
            values.insert(rating / people);
        }

        cout << values.size() << '\n';

        for (int64_t value : values) {
            cout << value << ' ';
        }

        cout << '\n';
    }
}
