#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count, wave, time;
    cin >> count >> wave >> time;
    cout << min({time, wave, count + wave - time}) << '\n';
}
