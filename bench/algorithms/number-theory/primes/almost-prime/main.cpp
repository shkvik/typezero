#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> divisors(size + 1);
    int64_t count = 0;

    for (int64_t number = 2; number <= size; number++) {
        if (divisors[number] == 0) {
            for (int64_t multiple = 2 * number; multiple <= size; multiple += number) {
                divisors[multiple]++;
            }
        }
        if (divisors[number] == 2) {
            count++;
        }
    }

    cout << count << '\n';
}
