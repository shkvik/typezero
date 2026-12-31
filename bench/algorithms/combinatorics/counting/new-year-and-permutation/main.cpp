#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, modulo;
    cin >> size >> modulo;
    vector<int64_t> factorials = {1};

    for (int64_t factor = 1; factor <= size; factor++) {
        factorials.push_back(factorials.back() * factor % modulo);
    }

    int64_t answer = 0;

    for (int64_t length = 1; length <= size; length++) {
        int64_t places = size - length + 1;
        answer = (answer + factorials[length] * places % modulo * factorials[places]) % modulo;
    }

    cout << answer << '\n';
}
