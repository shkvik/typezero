#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

using Matrix = vector<vector<int64_t>>;

struct Node {
    array<int64_t, 26> goals = {};
    bool isEnd = false;
};

// The pairs of nodes that can be reached; a pair is kept with the smaller node first.
struct States {
    map<pair<int64_t, int64_t>, int64_t> places;
    vector<pair<int64_t, int64_t>> list;

    int64_t placeOf(int64_t one, int64_t other) {
        pair<int64_t, int64_t> own = minmax(one, other);
        auto [found, isNew] = places.try_emplace(own, list.size());

        if (isNew) {
            list.push_back(own);
        }

        return found->second;
    }
};

vector<Node> readTree(int64_t count) {
    vector<Node> nodes(1);

    for (const string& word : readList<string>(count)) {
        int64_t node = 0;

        for (char letter : word) {
            if (nodes[node].goals[letter - 'a'] == 0) {
                nodes[node].goals[letter - 'a'] = nodes.size();
                nodes.emplace_back();
            }

            node = nodes[node].goals[letter - 'a'];
        }

        nodes[node].isEnd = true;
    }

    return nodes;
}

Matrix squared(const Matrix& matrix) {
    size_t size = matrix.size();
    Matrix result(size, vector<int64_t>(size));

    for (size_t row = 0; row < size; row++) {
        for (size_t middle = 0; middle < size; middle++) {
            int64_t value = matrix[row][middle];

            if (value == 0) {
                continue;
            }

            for (size_t column = 0; column < size; column++) {
                result[row][column] = (result[row][column] + value * matrix[middle][column]) % modulo;
            }
        }
    }

    return result;
}

int main() {
    int64_t count, length;
    cin >> count >> length;
    vector<Node> nodes = readTree(count);
    States states;
    vector<pair<int64_t, int64_t>> edges;
    states.placeOf(0, 0);

    for (size_t head = 0; head < states.list.size(); head++) {
        for (int letter = 0; letter < 26; letter++) {
            int64_t one = nodes[states.list[head].first].goals[letter];
            int64_t other = nodes[states.list[head].second].goals[letter];

            if (one == 0 || other == 0) {
                continue;
            }

            edges.emplace_back(head, states.placeOf(one, other));

            if (nodes[one].isEnd) {
                edges.emplace_back(head, states.placeOf(0, other));
            }
            if (nodes[other].isEnd) {
                edges.emplace_back(head, states.placeOf(one, 0));
            }
            if (nodes[one].isEnd && nodes[other].isEnd) {
                edges.emplace_back(head, 0);
            }
        }
    }

    size_t size = states.list.size();
    Matrix square(size, vector<int64_t>(size));
    vector<int64_t> row(size);
    row[0] = 1;

    for (auto [from, to] : edges) {
        square[from][to]++;
    }

    for (int64_t left = length; left > 0; left /= 2) {
        if (left % 2 == 1) {
            vector<int64_t> following(size);

            for (size_t from = 0; from < size; from++) {
                for (size_t to = 0; to < size; to++) {
                    following[to] = (following[to] + row[from] * square[from][to]) % modulo;
                }
            }

            row = following;
        }
        if (left > 1) {
            square = squared(square);
        }
    }

    cout << row[0] << '\n';
}
