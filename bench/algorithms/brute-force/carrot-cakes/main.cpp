#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t cakes, time, batch, build;
    cin >> cakes >> time >> batch >> build;
    int64_t batches = (cakes + batch - 1) / batch;
    cout << ((batches - 1) * time > build ? "YES" : "NO") << '\n';
}
