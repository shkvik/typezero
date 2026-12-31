#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

bool isPart(int64_t one, int64_t other) {
    return one != other && other % one == 0;
}

vector<int64_t> component(const vector<int64_t>& labels, int64_t start) {
    vector<int64_t> found = {start};

    for (size_t head = 0; head < found.size(); head++) {
        for (int64_t other : labels) {
            bool isLinked = isPart(found[head], other) || isPart(other, found[head]);

            if (isLinked && !ranges::contains(found, other)) {
                found.push_back(other);
            }
        }
    }

    return found;
}

// The orders to put all the boxes into piles; a mask has the sources that a box can go to.
int64_t piles(const vector<int64_t>& masks, size_t sources) {
    int64_t full = (1 << sources) - 1;
    int64_t size = masks.size();
    vector<vector<int64_t>> ways(full + 1, vector<int64_t>(size + 1));

    for (int64_t mask : masks) {
        ways[mask][1]++;
    }

    for (int64_t seen = 1; seen <= full; seen++) {
        int64_t inside = 0;
        vector<int64_t> outside;

        for (int64_t mask : masks) {
            if ((mask & seen) == mask) {
                inside++;
            } else if ((mask & seen) != 0) {
                outside.push_back(mask);
            }
        }

        for (int64_t taken = 1; taken < size; taken++) {
            int64_t own = ways[seen][taken] % modulo;

            if (own == 0) {
                continue;
            }
            if (inside > taken) {
                ways[seen][taken + 1] += own * (inside - taken) % modulo;
            }

            for (int64_t mask : outside) {
                ways[seen | mask][taken + 1] += own;
            }
        }
    }

    return ways[full][size] % modulo;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> labels = readInts(size);
    Factorials factorials(100, modulo);
    set<int64_t> visited;
    int64_t total = 0;
    int64_t answer = 1;

    for (int64_t label : labels) {
        if (visited.contains(label)) {
            continue;
        }

        vector<int64_t> boxes = component(labels, label);
        vector<int64_t> sources;
        vector<int64_t> masks;
        visited.insert(boxes.begin(), boxes.end());

        for (int64_t box : boxes) {
            if (ranges::none_of(boxes, [&](int64_t other) { return isPart(other, box); })) {
                sources.push_back(box);
            }
        }

        for (int64_t box : boxes) {
            int64_t mask = 0;

            for (size_t index = 0; index < sources.size(); index++) {
                mask |= isPart(sources[index], box) ? 1 << index : 0;
            }
            if (mask > 0) {
                masks.push_back(mask);
            }
        }
        if (masks.size() < 2) {
            continue;
        }

        int64_t moves = masks.size() - 1;
        total += moves;
        answer = answer * piles(masks, sources.size()) % modulo * factorials.choose(total, moves) % modulo;
    }

    cout << answer << '\n';
}
