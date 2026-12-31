#include "../../../shared/shared.hpp"

using namespace std;

constexpr int far = 1000;

int main() {
    int size, jump;
    string lilies;
    cin >> size >> jump >> lilies;
    vector<int> steps = {0};

    for (int place = 1; place < size; place++) {
        int best = *min_element(steps.begin() + max(0, place - jump), steps.end()) + 1;
        steps.push_back(lilies[place] == '1' ? best : far);
    }

    cout << (steps.back() >= far ? -1 : steps.back()) << '\n';
}
