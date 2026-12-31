#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t far = 1000;
constexpr int64_t none = -1;

struct Laboratory {
    int64_t size;
    string people;

    bool isRoom(int64_t cell) const {
        return people[cell] >= '0' && people[cell] <= '9';
    }

    vector<int64_t> near(int64_t cell) const {
        int64_t row = cell / size;
        int64_t column = cell % size;
        vector<int64_t> list;

        if (row > 0 && isRoom(cell - size)) {
            list.push_back(cell - size);
        }
        if (row + 1 < size && isRoom(cell + size)) {
            list.push_back(cell + size);
        }
        if (column > 0 && isRoom(cell - 1)) {
            list.push_back(cell - 1);
        }
        if (column + 1 < size && isRoom(cell + 1)) {
            list.push_back(cell + 1);
        }

        return list;
    }

    // When the danger comes to each cell.
    vector<int64_t> infected() const {
        vector<int64_t> times(people.size(), far);
        vector<int64_t> queue = {static_cast<int64_t>(people.find('Z'))};
        times[queue[0]] = 0;

        for (size_t head = 0; head < queue.size(); head++) {
            int64_t cell = queue[head];

            for (int64_t later : near(cell)) {
                if (times[later] == far) {
                    times[later] = times[cell] + 1;
                    queue.push_back(later);
                }
            }
        }

        return times;
    }

    // The cells that a person from this one can get to alive.
    vector<int64_t> reachable(int64_t start, int64_t time, const vector<int64_t>& danger) const {
        vector<int64_t> steps(people.size(), far);
        vector<int64_t> queue = {start};
        steps[start] = 0;

        for (size_t head = 0; head < queue.size(); head++) {
            int64_t cell = queue[head];
            int64_t step = steps[cell] + 1;

            if (step > time || step > danger[cell]) {
                continue;
            }

            for (int64_t later : near(cell)) {
                if (steps[later] == far && step <= danger[later]) {
                    steps[later] = step;
                    queue.push_back(later);
                }
            }
        }

        return queue;
    }
};

// People of a cell go to its goals; to take a full one, somebody has to go from it to another.
struct Rescue {
    vector<vector<int64_t>> goals;
    vector<int64_t> room;
    vector<vector<int64_t>> flows;

    bool rescue(int64_t start) {
        int64_t cells = ssize(goals);
        vector<int64_t> from(cells, none);
        vector<int64_t> back(cells, none);
        vector<int64_t> queue = {start};
        back[start] = start;

        for (size_t head = 0; head < queue.size(); head++) {
            int64_t cell = queue[head];

            for (int64_t goal : goals[cell]) {
                if (from[goal] != none) {
                    continue;
                }

                from[goal] = cell;

                if (room[goal] > 0) {
                    room[goal]--;

                    for (int64_t place = goal;;) {
                        int64_t own = from[place];
                        flows[own][place]++;

                        if (own == start) {
                            return true;
                        }

                        place = back[own];
                        flows[own][place]--;
                    }
                }

                for (int64_t other = 0; other < cells; other++) {
                    if (back[other] == none && flows[other][goal] > 0) {
                        back[other] = goal;
                        queue.push_back(other);
                    }
                }
            }
        }

        return false;
    }
};

string readField(int64_t size) {
    string field;

    for (const string& line : readList<string>(size)) {
        field += line;
    }

    return field;
}

int64_t countOf(char letter) {
    return letter >= '0' && letter <= '9' ? letter - '0' : 0;
}

int main() {
    int64_t size, time;
    cin >> size >> time;
    Laboratory laboratory{size, readField(size)};
    string capsules = readField(size);
    vector<int64_t> infected = laboratory.infected();
    int64_t cells = size * size;
    Rescue rescue{vector<vector<int64_t>>(cells), {}, vector<vector<int64_t>>(cells, vector<int64_t>(cells))};

    for (int64_t cell = 0; cell < cells; cell++) {
        rescue.room.push_back(countOf(capsules[cell]));

        if (laboratory.isRoom(cell)) {
            rescue.goals[cell] = laboratory.reachable(cell, time, infected);
        }
    }

    int64_t saved = 0;

    for (int64_t cell = 0; cell < cells; cell++) {
        for (int64_t left = countOf(laboratory.people[cell]); left > 0 && rescue.rescue(cell); left--) {
            saved++;
        }
    }

    cout << saved << '\n';
}
