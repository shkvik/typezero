// What the solutions in C++ share: the standard headers, reading the input, powers modulo a number, binomials.
#pragma once

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <functional>
#include <iomanip>
#include <iostream>
#include <map>
#include <memory>
#include <numeric>
#include <queue>
#include <set>
#include <sstream>
#include <string>
#include <tuple>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

inline const bool isInputFast = (std::ios::sync_with_stdio(false), std::cin.tie(nullptr), true);

inline std::string readText() {
    std::string line;
    std::getline(std::cin, line);

    size_t last = line.find_last_not_of(" \r\n\t");
    size_t first = line.find_first_not_of(" \t");

    return last == std::string::npos ? "" : line.substr(first, last - first + 1);
}

template <class T>
std::vector<T> readList(size_t size) {
    std::vector<T> list(size);

    for (T& value : list) {
        std::cin >> value;
    }

    return list;
}

inline std::vector<int64_t> readInts(size_t size) {
    return readList<int64_t>(size);
}

// The number at an index, 0 outside of the list.
inline int64_t at(const std::vector<int64_t>& list, int64_t index) {
    return index < 0 || index >= std::ssize(list) ? 0 : list[index];
}

inline int64_t sumOf(const std::vector<int64_t>& list) {
    return std::accumulate(list.begin(), list.end(), int64_t(0));
}

inline int64_t power(int64_t base, int64_t exponent, int64_t modulo) {
    int64_t result = 1 % modulo;
    int64_t square = base % modulo;

    for (int64_t left = exponent; left > 0; left /= 2) {
        if (left % 2 == 1) {
            result = result * square % modulo;
        }

        square = square * square % modulo;
    }

    return result;
}

class Factorials {
    std::vector<int64_t> direct;
    std::vector<int64_t> inverse;
    int64_t modulo;

public:
    Factorials(int64_t size, int64_t modulo) : direct(size + 1, 1), inverse(size + 1), modulo(modulo) {
        for (int64_t index = 1; index <= size; index++) {
            direct[index] = direct[index - 1] * index % modulo;
        }

        int64_t last = power(direct[size], modulo - 2, modulo);

        for (int64_t index = size; index >= 0; index--) {
            inverse[index] = last;
            last = last * index % modulo;
        }
    }

    int64_t of(int64_t size) const {
        return direct[size];
    }

    // Ways to take some of all the things in order.
    int64_t arrange(int64_t all, int64_t taken) const {
        return taken < 0 || taken > all ? 0 : direct[all] * inverse[all - taken] % modulo;
    }

    // Ways to take some of all the things in any order.
    int64_t choose(int64_t all, int64_t taken) const {
        return taken < 0 || taken > all ? 0 : arrange(all, taken) * inverse[taken] % modulo;
    }
};
