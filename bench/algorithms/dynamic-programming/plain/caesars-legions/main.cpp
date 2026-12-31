#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 100'000'000;

int main() {
    int64_t footmen, horsemen, mostFoot, mostHorse;
    cin >> footmen >> horsemen >> mostFoot >> mostHorse;
    // The lines by the numbers of men and by who stands at the end.
    vector<vector<int64_t>> lastFoot(footmen + 1, vector<int64_t>(horsemen + 1));
    vector<vector<int64_t>> lastHorse = lastFoot;
    lastFoot[0][0] = 1;
    lastHorse[0][0] = 1;

    for (int64_t foot = 0; foot <= footmen; foot++) {
        for (int64_t horse = foot == 0 ? 1 : 0; horse <= horsemen; horse++) {
            int64_t first = 0;
            int64_t second = 0;

            for (int64_t run = 1; run <= min(mostFoot, foot); run++) {
                first += lastHorse[foot - run][horse];
            }

            for (int64_t run = 1; run <= min(mostHorse, horse); run++) {
                second += lastFoot[foot][horse - run];
            }

            lastFoot[foot][horse] = first % modulo;
            lastHorse[foot][horse] = second % modulo;
        }
    }

    cout << (lastFoot[footmen][horsemen] + lastHorse[footmen][horsemen]) % modulo << '\n';
}
