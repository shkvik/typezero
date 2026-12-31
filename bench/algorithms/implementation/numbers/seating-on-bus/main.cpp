#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, people;
    cin >> rows >> people;

    for (int64_t seat = 1; seat <= 2 * rows; seat++) {
        if (seat + 2 * rows <= people) {
            cout << seat + 2 * rows << ' ';
        }
        if (seat <= people) {
            cout << seat << ' ';
        }
    }
}
