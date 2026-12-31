#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers(size + 1, -1);

    for (int64_t number = size; number >= 0; number--) {
        if (numbers[number] >= 0) {
            continue;
        }

        int64_t whole = 1;

        while (whole <= number) {
            whole *= 2;
        }

        int64_t other = number ^ (whole - 1);
        numbers[number] = other;
        numbers[other] = number;
    }

    cout << size * (size + 1) << '\n';

    for (int64_t number : numbers) {
        cout << number << ' ';
    }
}
