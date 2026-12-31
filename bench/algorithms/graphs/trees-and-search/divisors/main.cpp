#include "../../../shared/shared.hpp"

using namespace std;

constexpr size_t most = 100'000;

// A number that is being unfolded: how many steps are left and which divisor goes next.
struct Frame {
    int64_t value;
    int64_t steps;
    size_t place;
};

int main() {
    int64_t number, steps;
    cin >> number >> steps;
    vector<int64_t> divisors;

    for (int64_t divisor = 1; divisor * divisor <= number; divisor++) {
        if (number % divisor == 0) {
            divisors.push_back(divisor);

            if (divisor * divisor != number) {
                divisors.push_back(number / divisor);
            }
        }
    }

    sort(divisors.begin(), divisors.end());
    vector<int64_t> found;

    if (number > 1 && steps >= int64_t(most)) {
        found.assign(most, 1);
    }

    unordered_map<int64_t, vector<int64_t>> known;
    vector<Frame> stack = {{number, steps, 0}};

    while (!stack.empty() && found.size() < most) {
        Frame& top = stack.back();

        if (top.steps == 0 || top.value == 1) {
            found.push_back(top.value);
            stack.pop_back();
            continue;
        }

        vector<int64_t>& own = known[top.value];

        if (own.empty()) {
            copy_if(divisors.begin(), divisors.end(), back_inserter(own),
                    [&](int64_t divisor) { return top.value % divisor == 0; });
        }
        if (top.place == own.size()) {
            stack.pop_back();
            continue;
        }

        int64_t divisor = own[top.place++];
        stack.push_back({divisor, top.steps - 1, 0});
    }

    for (int64_t value : found) {
        cout << value << ' ';
    }

    cout << '\n';
}
