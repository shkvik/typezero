#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers;
    int64_t product = 1;

    for (int64_t number = 1; number < size; number++) {
        if (gcd(number, size) == 1) {
            numbers.push_back(number);
            product = product * number % size;
        }
    }
    if (product != 1) {
        erase(numbers, product);
    }

    cout << numbers.size() << '\n';

    for (int64_t number : numbers) {
        cout << number << ' ';
    }
}
