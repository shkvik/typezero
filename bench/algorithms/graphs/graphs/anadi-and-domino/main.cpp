#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int vertices, edges;
    cin >> vertices >> edges;
    vector<unsigned> near(vertices);

    for (int index = 0; index < edges; index++) {
        int first, second;
        cin >> first >> second;
        near[first - 1] |= 1u << second;
        near[second - 1] |= 1u << first;
    }

    // Two of seven vertices get the same number, and their common neighbours lose an edge.
    int lost = vertices < 7 ? 0 : edges;

    for (int first = 0; first < vertices; first++) {
        for (int second = first + 1; second < vertices; second++) {
            lost = min(lost, popcount(near[first] & near[second]));
        }
    }

    cout << edges - lost << '\n';
}
