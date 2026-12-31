#include "../../../shared/shared.hpp"

using namespace std;

bool isPrime(int64_t value) {
    for (int64_t divisor = 2; divisor * divisor <= value; divisor++) {
        if (value % divisor == 0) {
            return false;
        }
    }

    return true;
}

// The numbers up to a limit that have only small prime factors, in order.
vector<int64_t> smooth(int64_t largest, int64_t most) {
    vector<int64_t> numbers = {1};

    for (int64_t factor = 2; factor <= largest; factor++) {
        if (!isPrime(factor)) {
            continue;
        }

        vector<int64_t> merged;
        size_t place = 0;
        size_t source = 0;

        while (true) {
            int64_t own = place < numbers.size() ? numbers[place] : most + 1;
            int64_t later = source < merged.size() ? merged[source] * factor : most + 1;

            if (min(own, later) > most) {
                break;
            }

            (own < later ? place : source)++;
            merged.push_back(min(own, later));
        }

        numbers = merged;
    }

    return numbers;
}

int main() {
    int64_t low, high, moves;
    cin >> low >> high >> moves;
    vector<int64_t> numbers = smooth(moves, high);
    vector<int64_t> steps(numbers.size(), 1000);
    vector<char> isGood(numbers.size());
    steps[0] = 0;

    for (int64_t factor = 2; factor <= moves; factor++) {
        size_t source = 0;

        for (size_t index = 0; index < numbers.size(); index++) {
            while (numbers[source] * factor < numbers[index]) {
                source++;
            }
            if (numbers[source] * factor == numbers[index]) {
                steps[index] = min(steps[index], steps[source] + 1);
                isGood[index] = isGood[index] || steps[index] + factor <= moves;
            }
        }
    }

    int64_t total = 0;

    for (size_t index = 0; index < numbers.size(); index++) {
        total += numbers[index] >= low && isGood[index] ? 1 : 0;
    }

    cout << total << '\n';
}
