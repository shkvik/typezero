#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t far = 1'000'000'000;

struct Arc {
    int64_t from;
    int64_t to;
    int64_t room;
    int64_t cost;
    bool isSquare;
    int64_t flow = 0;

    // The price of one more person along the arc, or of one less on the way back.
    int64_t price(bool isBack) const {
        int64_t sign = isBack ? -1 : 1;

        return isSquare ? cost * (2 * sign * flow + 1) : cost * sign;
    }
};

struct Network {
    vector<Arc> arcs;
    vector<vector<int64_t>> near;

    void connect(int64_t from, int64_t to, int64_t room, int64_t cost, bool isSquare) {
        near[from].push_back(ssize(arcs));
        near[to].push_back(ssize(arcs));
        arcs.push_back({from, to, room, cost, isSquare});
    }

    // Sends one more person in the cheapest way.
    int64_t send(int64_t source, int64_t sink) {
        vector<int64_t> costs(near.size(), far);
        vector<int64_t> through(near.size());
        vector<bool> isQueued(near.size());
        vector<int64_t> queue = {source};
        costs[source] = 0;

        for (size_t head = 0; head < queue.size(); head++) {
            int64_t node = queue[head];
            isQueued[node] = false;

            for (int64_t index : near[node]) {
                const Arc& arc = arcs[index];
                bool isBack = arc.to == node;

                if (arc.flow == (isBack ? 0 : arc.room)) {
                    continue;
                }

                int64_t goal = isBack ? arc.from : arc.to;
                int64_t cost = costs[node] + arc.price(isBack);

                if (cost < costs[goal]) {
                    costs[goal] = cost;
                    through[goal] = index;

                    if (!isQueued[goal]) {
                        isQueued[goal] = true;
                        queue.push_back(goal);
                    }
                }
            }
        }

        for (int64_t node = sink; node != source;) {
            Arc& arc = arcs[through[node]];
            bool isForward = arc.to == node;
            arc.flow += isForward ? 1 : -1;
            node = isForward ? arc.from : arc.to;
        }

        return costs[sink];
    }
};

int main() {
    int64_t crossroads, streets, people, waiting, crowd;
    cin >> crossroads >> streets >> people >> waiting >> crowd;
    int64_t time = crossroads + people + 1;
    int64_t source = crossroads * time;
    int64_t sink = source + 1;
    Network network{{}, vector<vector<int64_t>>(sink + 1)};

    for (int64_t home : readInts(people)) {
        network.connect(source, (home - 1) * time, 1, 0, false);
    }

    for (int64_t moment = 0; moment < time; moment++) {
        network.connect(moment, sink, people, moment * waiting, false);

        for (int64_t node = moment; node < source && moment + 1 < time; node += time) {
            network.connect(node, node + 1, people, 0, false);
        }
    }

    for (int64_t street = 0; street < streets; street++) {
        int64_t x, y;
        cin >> x >> y;

        for (int64_t moment = 0; moment + 1 < time; moment++) {
            int64_t first = (x - 1) * time + moment;
            int64_t second = (y - 1) * time + moment;
            network.connect(first, second + 1, people, crowd, true);
            network.connect(second, first + 1, people, crowd, true);
        }
    }

    int64_t discontent = 0;

    for (int64_t person = 0; person < people; person++) {
        discontent += network.send(source, sink);
    }

    cout << discontent << '\n';
}
