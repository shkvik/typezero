#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string left, second;
    cin >> left >> second;
    sort(left.begin(), left.end());

    if (left.size() < second.size()) {
        cout << string(left.rbegin(), left.rend()) << '\n';

        return 0;
    }

    string answer;

    while (!left.empty()) {
        size_t taken = left.size() - 1;

        while (answer + left[taken] + left.substr(0, taken) + left.substr(taken + 1) > second) {
            taken--;
        }

        answer += left[taken];
        left.erase(taken, 1);
    }

    cout << answer << '\n';
}
