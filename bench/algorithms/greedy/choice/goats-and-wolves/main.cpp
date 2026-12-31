#include "../../../shared/shared.hpp"

using namespace std;

// What is on the bank of a state besides the wolves: all the goats, as many goats as wolves, no goats.
constexpr int64_t full = 0;
constexpr int64_t same = 1;
constexpr int64_t none = 2;

struct Banks {
    int64_t animals;
    int64_t width;
    vector<int64_t> steps;
    vector<int64_t> following;
    vector<int64_t> list;

    explicit Banks(int64_t animals)
        : animals(animals), width(animals + 2), steps(6 * width, -1), following(6 * width) {
        iota(following.begin(), following.end(), 0);
    }

    // The first place from the given one on that is not visited yet.
    int64_t freeFrom(int64_t place) {
        int64_t root = place;

        while (following[root] != root) {
            root = following[root];
        }

        while (place != root) {
            place = exchange(following[place], root);
        }

        return root;
    }

    void visit(int64_t place, int64_t count) {
        if (steps[place] == -1) {
            steps[place] = count;
            following[place] = place + 1;
            list.push_back(place);
        }
    }

    // Visits the other bank when from "low" to "high" wolves stay here.
    void reach(int64_t side, int64_t kind, int64_t low, int64_t high, int64_t count) {
        int64_t to = min(animals, animals - low);
        int64_t other = (1 - side) * 3;
        int64_t start = (other + 2 - kind) * width;
        int64_t wolves = max<int64_t>(0, animals - high);

        while (wolves <= to) {
            wolves = freeFrom(start + wolves) - start;

            if (wolves > to) {
                break;
            }

            visit(start + wolves, count);

            if (kind == same && wolves == animals) {
                visit((other + full) * width + wolves, count);
            }
            if (kind == same && wolves == 0) {
                visit((other + none) * width, count);
            }
        }
    }
};

int main() {
    int64_t animals, room;
    cin >> animals >> room;
    Banks banks(animals);
    int64_t width = banks.width;
    banks.visit(animals, 0);
    banks.visit(width + animals, 0);

    for (size_t head = 0; head < banks.list.size(); head++) {
        int64_t state = banks.list[head];
        int64_t count = banks.steps[state] + 1;
        int64_t kind = state / width % 3;
        int64_t side = state / width / 3;
        int64_t wolves = state % width;

        if (kind == full) {
            banks.reach(side, full, max<int64_t>(0, wolves - room), wolves - 1, count);
            banks.reach(side, same, max<int64_t>(0, (animals + wolves - room + 1) / 2),
                        min(wolves, animals - 1), count);
            if (animals <= room) {
                banks.reach(side, none, max<int64_t>(0, wolves - (room - animals)), wolves, count);
            }
        } else if (kind == same) {
            banks.reach(side, same, max<int64_t>(0, wolves - room / 2), wolves - 1, count);

            if (wolves > 0) {
                banks.reach(side, none, max<int64_t>(0, 2 * wolves - room), wolves, count);
            }
        } else {
            banks.reach(side, none, max<int64_t>(0, wolves - room), wolves - 1, count);
        }
    }

    int64_t best = banks.steps[(3 + full) * width + animals];
    int64_t other = banks.steps[(3 + same) * width + animals];

    if (best < 0 || (other >= 0 && other < best)) {
        best = other;
    }

    cout << best << '\n';
}
