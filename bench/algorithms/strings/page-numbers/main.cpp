#include "../../shared/shared.hpp"

using namespace std;

int main() {
    set<int64_t> pages;

    for (int64_t page; cin >> page; cin.ignore()) {
        pages.insert(page);
    }

    bool isFirst = true;

    for (int64_t page = 1; page <= 1000; page++) {
        if (!pages.contains(page)) {
            continue;
        }

        int64_t start = page;

        while (pages.contains(page + 1)) {
            page++;
        }

        cout << (isFirst ? "" : ",") << start;

        if (start != page) {
            cout << '-' << page;
        }

        isFirst = false;
    }

    cout << '\n';
}
