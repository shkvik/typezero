#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, rank;
    cin >> size >> rank;
    vector<int64_t> left;
    vector<int64_t> right;
    int64_t rest = rank - 1;

    for (int64_t number = 1; number < size; number++) {
        int64_t half = 1LL << (size - number - 1);

        if (rest < half) {
            left.push_back(number);
        } else {
            right.push_back(number);
            rest -= half;
        }
    }

    left.push_back(size);
    left.insert(left.end(), right.rbegin(), right.rend());

    for (int64_t number : left) {
        cout << number << ' ';
    }
}
