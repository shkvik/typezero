#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> friends(size + 1);

    for (int64_t index = 1; index <= size; index++) {
        int64_t giver;
        cin >> giver;
        friends[giver] = index;
    }

    for (int64_t index = 1; index <= size; index++) {
        cout << friends[index] << ' ';
    }
}
