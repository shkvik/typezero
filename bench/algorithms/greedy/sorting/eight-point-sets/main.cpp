#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    set<pair<int64_t, int64_t>> points;
    set<int64_t> rows;
    set<int64_t> columns;

    for (int index = 0; index < 8; index++) {
        int64_t x, y;
        cin >> x >> y;
        points.emplace(x, y);
        rows.insert(x);
        columns.insert(y);
    }

    bool isGrid = points.size() == 8 && rows.size() == 3 && columns.size() == 3;
    bool isFine = isGrid && !points.contains({*next(rows.begin()), *next(columns.begin())});
    cout << (isFine ? "respectable" : "ugly") << '\n';
}
