#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t far = 1'000'000'000;

struct Edge {
    int64_t to;
    int64_t room;
    int64_t cost;
};

struct Network {
    vector<Edge> edges;
    vector<vector<int64_t>> near;

    void connect(int64_t from, int64_t to, int64_t room, int64_t cost) {
        near[from].push_back(ssize(edges));
        edges.push_back({to, room, cost});
        near[to].push_back(ssize(edges));
        edges.push_back({from, 0, -cost});
    }

    // The least cost of the largest flow.
    int64_t cheapest(int64_t source, int64_t sink) {
        int64_t total = 0;

        while (true) {
            vector<int64_t> costs(near.size(), far);
            vector<int64_t> through(near.size());
            vector<int64_t> queue = {source};
            costs[source] = 0;

            for (size_t head = 0; head < queue.size(); head++) {
                int64_t vertex = queue[head];

                for (int64_t index : near[vertex]) {
                    const Edge& edge = edges[index];
                    int64_t cost = costs[vertex] + edge.cost;

                    if (edge.room > 0 && cost < costs[edge.to]) {
                        costs[edge.to] = cost;
                        through[edge.to] = index;
                        queue.push_back(edge.to);
                    }
                }
            }
            if (costs[sink] == far) {
                return total;
            }

            total += costs[sink];

            for (int64_t vertex = sink; vertex != source;) {
                int64_t index = through[vertex];
                edges[index].room--;
                edges[index ^ 1].room++;
                vertex = edges[index ^ 1].to;
            }
        }
    }
};

int main() {
    int64_t size;
    string text;
    cin >> size >> text;
    vector<int64_t> beauty = readInts(size);
    int64_t half = size / 2;
    int64_t source = half + 26;
    int64_t sink = half + 27;
    Network network{{}, vector<vector<int64_t>>(half + 28)};

    for (int64_t letter = 0; letter < 26; letter++) {
        char own = static_cast<char>('a' + letter);
        network.connect(source, letter, std::count(text.begin(), text.end(), own), 0);

        for (int64_t pair = 0; pair < half; pair++) {
            int64_t gain = 0;

            for (int64_t place : {pair, size - 1 - pair}) {
                if (text[place] == own) {
                    gain = max(gain, beauty[place]);
                }
            }

            network.connect(letter, 26 + pair, 1, -gain);
        }
    }

    for (int64_t pair = 0; pair < half; pair++) {
        network.connect(26 + pair, sink, 2, 0);
    }

    cout << -network.cheapest(source, sink) << '\n';
}
