#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string commands;
    cin >> size >> commands;
    int64_t returns = 0;

    for (int64_t from = 0; from < size; from++) {
        int64_t x = 0;
        int64_t y = 0;

        for (int64_t place = from; place < size; place++) {
            char command = commands[place];
            x += command == 'R' ? 1 : command == 'L' ? -1 : 0;
            y += command == 'U' ? 1 : command == 'D' ? -1 : 0;

            returns += x == 0 && y == 0 ? 1 : 0;
        }
    }

    cout << returns << '\n';
}
