#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t steps, known, least, most;
    cin >> steps >> known >> least >> most;
    vector<int64_t> temperatures = readInts(known);
    auto [lowest, highest] = ranges::minmax(temperatures);
    int64_t missing = (lowest == least ? 0 : 1) + (highest == most ? 0 : 1);
    bool isInside = lowest >= least && highest <= most;
    cout << (isInside && steps - known >= missing ? "Correct" : "Incorrect") << '\n';
}
