#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t suits, ranks;
    cin >> suits >> ranks;
    vector<int64_t> paths(ranks + 2);
    paths[0] = 1;

    for (int64_t card = 0; card < ranks; card++) {
        vector<int64_t> longer(ranks + 2);

        for (int64_t extra = 0; extra <= ranks; extra++) {
            longer[extra] = (at(paths, extra - 1) + paths[extra + 1]) % modulo;
        }

        paths = longer;
    }

    vector<int64_t> ways(ranks + 1);
    ways[0] = 1;

    for (int64_t suit = 1; suit < suits; suit++) {
        vector<int64_t> more(ranks + 1);

        for (int64_t extra = 0; extra <= ranks; extra++) {
            for (int64_t own = 0; own <= extra; own++) {
                more[extra] = (more[extra] + ways[extra - own] * paths[own]) % modulo;
            }
        }

        ways = more;
    }

    int64_t total = 0;

    for (int64_t extra = 0; extra <= ranks; extra++) {
        total = (total + ways[extra] * paths[extra]) % modulo;
    }

    cout << total << '\n';
}
