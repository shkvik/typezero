#include "../../../shared/shared.hpp"

using namespace std;

map<int64_t, int64_t> piecesOf(int64_t length, int64_t depth) {
    map<int64_t, int64_t> sizes = {{length, 1}};

    for (int64_t level = 1; level < depth; level++) {
        map<int64_t, int64_t> later;

        for (const auto& [size, times] : sizes) {
            if (size <= 1) {
                later[size] += times;
            } else {
                later[size / 2] += times;
                later[size - size / 2] += times;
            }
        }

        sizes = later;

        if (sizes.size() == 1 && sizes.contains(1)) {
            break;
        }
    }

    return sizes;
}

int main() {
    int64_t length, depth, modulo;
    cin >> length >> depth >> modulo;
    vector<int64_t> inverses = {0, 1};
    vector<int64_t> harmonic = {0, 1};

    for (int64_t index = 2; index <= 2 * length + 2; index++) {
        inverses.push_back((modulo - modulo / index) * inverses[modulo % index] % modulo);
        harmonic.push_back((harmonic.back() + inverses.back()) % modulo);
    }

    int64_t half = inverses[2];
    auto between = [&](int64_t first, int64_t second) {
        int64_t sum = first * second % modulo * half % modulo;

        for (int64_t place = 1; place <= first; place++) {
            sum += harmonic[place] - harmonic[place + second];
        }

        return (sum % modulo + modulo) % modulo;
    };

    map<int64_t, int64_t> sizes = piecesOf(length, depth);
    int64_t total = 0;

    for (auto piece = sizes.begin(); piece != sizes.end(); piece++) {
        auto [size, times] = *piece;
        int64_t inside = size * (size - 1) / 2 % modulo * half % modulo;
        total = (total + inside * times) % modulo;
        total = (total + times * (times - 1) / 2 % modulo * between(size, size)) % modulo;

        for (auto other = std::next(piece); other != sizes.end(); other++) {
            total = (total + times * other->second % modulo * between(size, other->first)) % modulo;
        }
    }

    cout << total << '\n';
}
