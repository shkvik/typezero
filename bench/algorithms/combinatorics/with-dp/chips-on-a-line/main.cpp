#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

// The least number of Fibonacci numbers with such a sum.
int64_t least(const vector<int64_t>& numbers, int64_t sum) {
    int64_t taken = 0;

    for (size_t index = numbers.size() - 1; index >= 1; index--) {
        if (numbers[index] <= sum) {
            sum -= numbers[index];
            taken++;
        }
    }

    return taken;
}

int main() {
    int64_t chips, points, cost;
    cin >> chips >> points >> cost;
    vector<int64_t> numbers = {1, 1};

    while (numbers.back() <= 55 * chips) {
        numbers.push_back(numbers.back() + numbers[numbers.size() - 2]);
    }

    int64_t heaviest = numbers[points - 1];
    // The ways to put the taken chips on the first points, by the sum.
    vector<vector<int64_t>> cells(points, vector<int64_t>(heaviest * chips + 1));

    for (vector<int64_t>& row : cells) {
        row[0] = 1;
    }

    for (int64_t taken = 1; taken <= chips; taken++) {
        for (int64_t point = 0; point < points; point++) {
            int64_t step = numbers[point];

            for (int64_t sum = heaviest * taken; sum >= 0; sum--) {
                int64_t before = point > 0 ? cells[point - 1][sum] : 0;
                cells[point][sum] = (before + (sum >= step ? cells[point][sum - step] : 0)) % modulo;
            }
        }
    }

    int64_t total = 0;

    for (int64_t sum = 0; sum < ssize(cells.back()); sum++) {
        if (least(numbers, sum) == cost) {
            total = (total + cells.back()[sum]) % modulo;
        }
    }

    cout << total << '\n';
}
