#include "../../shared/shared.hpp"

using namespace std;

int main() {
    bool isProper = true;

    for (const string& line : readList<string>(8)) {
        isProper &= line == "WBWBWBWB" || line == "BWBWBWBW";
    }

    cout << (isProper ? "YES" : "NO") << '\n';
}
