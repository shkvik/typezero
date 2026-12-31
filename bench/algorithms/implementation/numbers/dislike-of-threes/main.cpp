#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> liked;

    for (int64_t number = 1; liked.size() < 1000; number++) {
        if (number % 3 != 0 && number % 10 != 3) {
            liked.push_back(number);
        }
    }

    int64_t tests;
    cin >> tests;

    for (int64_t place : readInts(tests)) {
        cout << liked[place - 1] << '\n';
    }
}
