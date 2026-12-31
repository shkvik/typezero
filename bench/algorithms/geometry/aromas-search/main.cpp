#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t farAway = 40'000'000'000'000'000;

struct Node {
    int64_t x;
    int64_t y;
};

int64_t between(Node one, Node other) {
    return abs(one.x - other.x) + abs(one.y - other.y);
}

int main() {
    Node now, start;
    int64_t ax, ay, bx, by, seconds;
    cin >> now.x >> now.y >> ax >> ay >> bx >> by >> start.x >> start.y >> seconds;
    vector<Node> nodes;

    while (now.x <= farAway && now.y <= farAway) {
        nodes.push_back(now);
        now = {now.x * ax + bx, now.y * ay + by};
    }

    int64_t best = 0;

    for (size_t from = 0; from < nodes.size(); from++) {
        for (size_t to = from; to < nodes.size(); to++) {
            int64_t near = min(between(start, nodes[from]), between(start, nodes[to]));

            if (near + between(nodes[from], nodes[to]) <= seconds) {
                best = max<int64_t>(best, to - from + 1);
            }
        }
    }

    cout << best << '\n';
}
