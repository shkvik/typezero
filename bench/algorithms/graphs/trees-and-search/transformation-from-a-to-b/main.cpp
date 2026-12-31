#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t start, number;
    cin >> start >> number;
    vector<int64_t> steps = {number};

    while (number > start && (number % 2 == 0 || number % 10 == 1)) {
        number /= number % 2 == 0 ? 2 : 10;
        steps.push_back(number);
    }
    if (number != start) {
        cout << "NO\n";

        return 0;
    }

    reverse(steps.begin(), steps.end());
    cout << "YES\n" << steps.size() << '\n';

    for (int64_t step : steps) {
        cout << step << ' ';
    }

    cout << '\n';
}
