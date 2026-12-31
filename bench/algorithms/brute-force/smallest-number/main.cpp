#include "../../shared/shared.hpp"

using namespace std;

int64_t smallest(const vector<int64_t>& numbers, const vector<string>& signs) {
    if (numbers.size() == 1) {
        return numbers[0];
    }

    bool isSum = signs[4 - numbers.size()] == "+";
    int64_t best = INT64_MAX;

    for (size_t i = 0; i < numbers.size(); i++) {
        for (size_t j = i + 1; j < numbers.size(); j++) {
            vector<int64_t> rest = numbers;
            rest.erase(rest.begin() + j);
            rest.erase(rest.begin() + i);
            rest.push_back(isSum ? numbers[i] + numbers[j] : numbers[i] * numbers[j]);
            best = min(best, smallest(rest, signs));
        }
    }

    return best;
}

int main() {
    vector<int64_t> numbers = readInts(4);
    cout << smallest(numbers, readList<string>(3)) << '\n';
}
