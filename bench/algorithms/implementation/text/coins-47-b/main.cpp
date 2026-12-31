#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    map<char, int64_t> heavier = {{'A', 0}, {'B', 0}, {'C', 0}};

    for (const string& result : readList<string>(3)) {
        heavier[result[1] == '>' ? result[0] : result[2]]++;
    }

    string order(3, '?');

    for (auto [coin, wins] : heavier) {
        order[wins] = coin;
    }

    cout << (order.contains('?') ? "Impossible" : order) << '\n';
}
