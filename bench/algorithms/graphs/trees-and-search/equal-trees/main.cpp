#include "../../../shared/shared.hpp"

using namespace std;

// The set of the vertices above each one.
vector<uint64_t> ancestors(const vector<int64_t>& parents) {
    vector<uint64_t> masks(parents.size() + 1);

    for (size_t vertex = 0; vertex < masks.size(); vertex++) {
        for (size_t place = vertex; place != 0;) {
            place = parents[place - 1] - 1;
            masks[vertex] |= uint64_t(1) << place;
        }
    }

    return masks;
}

// The vertices that can not stay together with each one.
struct Conflicts {
    vector<uint64_t> masks;

    Conflicts(const vector<uint64_t>& first, const vector<uint64_t>& second) : masks(first.size()) {
        for (size_t vertex = 0; vertex < masks.size(); vertex++) {
            for (size_t other = 0; other < masks.size(); other++) {
                if (((first[vertex] ^ second[vertex]) >> other & 1) == 1) {
                    masks[other] |= uint64_t(1) << vertex;
                    masks[vertex] |= uint64_t(1) << other;
                }
            }
        }
    }

    // The most vertices without a conflict among the allowed ones.
    int largest(uint64_t allowed) const {
        if (allowed == 0) {
            return 0;
        }

        size_t worst = 0;
        int worstDegree = 0;

        for (size_t vertex = 0; vertex < masks.size(); vertex++) {
            if ((allowed >> vertex & 1) == 0) {
                continue;
            }

            int degree = popcount(masks[vertex] & allowed);

            if (degree <= 1) {
                return 1 + largest(allowed & ~(masks[vertex] | uint64_t(1) << vertex));
            }
            if (degree > worstDegree) {
                worst = vertex;
                worstDegree = degree;
            }
        }

        uint64_t without = allowed & ~(uint64_t(1) << worst);

        return max(largest(without), 1 + largest(without & ~masks[worst]));
    }
};

int main() {
    int size;
    cin >> size;
    vector<uint64_t> first = ancestors(readInts(size - 1));
    vector<uint64_t> second = ancestors(readInts(size - 1));
    cout << 2 * (size - Conflicts(first, second).largest((uint64_t(1) << size) - 1)) << '\n';
}
