#include "../../shared/shared.hpp"

using namespace std;

// How many people settle at least at a distance from the others on a free part of the street.
int64_t settled(int64_t size, int64_t distance, unordered_map<int64_t, int64_t>& known) {
    int64_t middle = (size + 1) / 2;

    if (middle < distance || size <= 0) {
        return 0;
    }
    if (auto ready = known.find(size); ready != known.end()) {
        return ready->second;
    }

    int64_t own = 1 + settled(middle - 1, distance, known) + settled(size - middle, distance, known);

    return known[size] = own;
}

int64_t countOf(int64_t length, int64_t distance) {
    unordered_map<int64_t, int64_t> known;

    return settled(length, distance, known);
}

int64_t findHouse(int64_t houses, int64_t person) {
    if (person <= 2) {
        return person == 1 ? 1 : houses;
    }

    int64_t wanted = person - 2;
    int64_t low = 1;
    int64_t high = houses;

    while (high - low > 1) {
        int64_t middle = low + (high - low) / 2;
        (countOf(houses - 2, middle) >= wanted ? low : high) = middle;
    }

    int64_t rank = wanted - countOf(houses - 2, low + 1);
    int64_t left = 1;
    int64_t length = houses - 2;

    while (true) {
        int64_t middle = (length + 1) / 2;

        if (middle <= low) {
            return low == 1 ? left + rank : left + middle;
        }

        int64_t first = countOf(middle - 1, low) - countOf(middle - 1, low + 1);

        if (rank <= first) {
            length = middle - 1;
        } else {
            rank -= first;
            left += middle;
            length -= middle;
        }
    }
}

int main() {
    int64_t houses, person;
    cin >> houses >> person;
    cout << findHouse(houses, person) << '\n';
}
