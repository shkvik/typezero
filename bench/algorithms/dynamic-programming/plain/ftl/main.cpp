#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t never = 9'000'000'000'000'000'000;

struct Laser {
    int64_t power;
    int64_t reload;
};

int main() {
    array<Laser, 2> lasers;

    for (Laser& laser : lasers) {
        cin >> laser.power >> laser.reload;
    }

    int64_t health, shield;
    cin >> health >> shield;
    // The earliest time to have such damage right after shooting from both of the lasers.
    vector<int64_t> best(health + 1, never);
    int64_t answer = never;
    best[0] = 0;

    for (int64_t damage = 0; damage < health; damage++) {
        int64_t start = best[damage];

        if (start == never) {
            continue;
        }

        for (int index = 0; index < 2; index++) {
            Laser own = lasers[index];
            Laser other = lasers[1 - index];

            for (int64_t shots = 1; shots <= health - damage; shots++) {
                int64_t moment = shots * own.reload;
                int64_t others = min(health, moment / other.reload);
                int64_t single = damage + shots * (own.power - shield) + others * (other.power - shield);

                if (others > 0) {
                    int64_t together = min(health, single + shield);
                    best[together] = min(best[together], start + moment);
                }
                if (single >= health) {
                    answer = min(answer, start + moment);
                    break;
                }
            }
        }
    }

    cout << min(answer, best[health]) << '\n';
}
