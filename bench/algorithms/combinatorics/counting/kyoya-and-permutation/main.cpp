#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, rest;
    cin >> size >> rest;
    vector<int64_t> ways = {1, 1};

    for (int64_t length = 2; length <= size; length++) {
        ways.push_back(ways[length - 1] + ways[length - 2]);
    }

    for (int64_t place = 1; place <= size; place++) {
        int64_t still = ways[size - place];

        if (rest <= still) {
            cout << place << ' ';
        } else {
            rest -= still;
            cout << place + 1 << ' ' << place << ' ';
            place++;
        }
    }
}
