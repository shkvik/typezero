#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length;
    cin >> length;
    vector<int64_t> pieces = readInts(3);
    vector<int64_t> most = {0};

    for (int64_t place = 1; place <= length; place++) {
        int64_t own = INT64_MIN / 2;

        for (int64_t piece : pieces) {
            if (piece <= place) {
                own = max(own, most[place - piece] + 1);
            }
        }

        most.push_back(own);
    }

    cout << most[length] << '\n';
}
