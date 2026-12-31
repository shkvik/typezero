#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t place;
    cin >> place;
    string line;

    for (int64_t number = 1; ssize(line) < place; number++) {
        line += to_string(number);
    }

    cout << line[place - 1] << '\n';
}
