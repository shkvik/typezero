#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> places = readInts(3);
    int64_t distance;
    cin >> distance;
    sort(places.begin(), places.end());
    int64_t left = max<int64_t>(0, distance - (places[1] - places[0]));
    int64_t right = max<int64_t>(0, distance - (places[2] - places[1]));
    cout << left + right << '\n';
}
