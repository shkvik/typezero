#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string program;
    cin >> program;
    int64_t size = 0;

    for (char command : program) {
        size = (size * 16 + string("><+-.,[]").find(command) + 8) % 1'000'003;
    }

    cout << size << '\n';
}
