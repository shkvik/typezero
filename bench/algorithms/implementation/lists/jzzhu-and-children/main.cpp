#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, gift;
    cin >> size >> gift;
    int64_t last = 0;
    int64_t most = 0;

    for (int64_t child = 1; child <= size; child++) {
        int64_t wish;
        cin >> wish;
        int64_t rounds = (wish + gift - 1) / gift;

        if (rounds >= most) {
            most = rounds;
            last = child;
        }
    }

    cout << last << '\n';
}
