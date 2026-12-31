#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size;
    cin >> size;
    Factorials factorials(size, modulo);
    int64_t half = (size - 1) / 2;
    vector<int64_t> answers(size + 1);
    int64_t later = 0;

    for (int64_t vertex = size; vertex >= 1; vertex--) {
        int64_t orders = factorials.of(size - vertex) * factorials.of(vertex - 1) % modulo;
        int64_t large = vertex == 1 ? orders : orders * factorials.choose(half, vertex - 1) % modulo;
        int64_t share = later * power(vertex, modulo - 2, modulo) % modulo;
        answers[vertex] = (large - share + modulo) % modulo;
        later = (later + answers[vertex]) % modulo;
    }

    for (int64_t vertex = 1; vertex <= size; vertex++) {
        cout << answers[vertex] << ' ';
    }
}
