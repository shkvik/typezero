#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t place;
    cin >> place;

    for (int64_t row = 1; place > row; row++) {
        place -= row;
    }

    cout << place << '\n';
}
