#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;
    unordered_set<int64_t> seen;

    while (seen.insert(number).second) {
        number++;

        while (number % 10 == 0) {
            number /= 10;
        }
    }

    cout << seen.size() << '\n';
}
