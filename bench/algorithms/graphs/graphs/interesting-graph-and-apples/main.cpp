#include "../../../shared/shared.hpp"

using namespace std;

struct Graph {
    vector<int64_t> degrees;
    vector<int64_t> parts;

    // Tells if the edge joins two parts.
    bool join(int64_t from, int64_t to) {
        int64_t own = parts[from];
        int64_t other = parts[to];
        degrees[from]++;
        degrees[to]++;
        replace(parts.begin(), parts.end(), other, own);

        return own != other;
    }

    // The edges that make one cycle of the paths.
    vector<pair<int64_t, int64_t>> complete() {
        vector<pair<int64_t, int64_t>> added;

        for (int64_t from = 1; from < ssize(parts); from++) {
            for (int64_t to = from + 1; to < ssize(parts); to++) {
                if (degrees[from] < 2 && degrees[to] < 2 && parts[from] != parts[to]) {
                    join(from, to);
                    added.push_back({from, to});
                }
            }
        }

        vector<int64_t> ends;

        for (int64_t vertex = 1; vertex < ssize(parts); vertex++) {
            ends.insert(ends.end(), 2 - degrees[vertex], vertex);
        }
        if (ends.size() == 2) {
            added.push_back({ends[0], ends[1]});
        }

        return added;
    }
};

int main() {
    int64_t vertices, edges;
    cin >> vertices >> edges;
    Graph graph{vector<int64_t>(vertices + 1), vector<int64_t>(vertices + 1)};
    iota(graph.parts.begin(), graph.parts.end(), 0);
    int64_t cycles = 0;

    for (int64_t edge = 0; edge < edges; edge++) {
        int64_t from, to;
        cin >> from >> to;
        cycles += graph.join(from, to) ? 0 : 1;
    }

    bool isRing = cycles == 1 && edges == vertices;

    if (*max_element(graph.degrees.begin(), graph.degrees.end()) > 2 || (cycles > 0 && !isRing)) {
        cout << "NO\n";

        return 0;
    }

    vector<pair<int64_t, int64_t>> added = graph.complete();
    cout << "YES\n" << added.size() << '\n';

    for (auto [from, to] : added) {
        cout << from << ' ' << to << '\n';
    }
}
