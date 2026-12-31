#include <algorithm>
#include <cstdint>
#include <functional>
#include <vector>

class Solution {
public:
    bool canBuildTree(const std::vector<int64_t>& sizes) {
        int64_t all = sizes.size();
        std::vector<int64_t> inner;

        for (int64_t size : sizes) {
            if (size > 1) {
                inner.push_back(size);
            }
        }

        int64_t leaves = all - inner.size();
        if (all == 1) {
            return leaves == 1;
        }

        std::sort(inner.begin(), inner.end(), std::greater<>());

        if (leaves <= static_cast<int64_t>(inner.size()) || inner.empty() || inner[0] != all) {
            return false;
        }

        std::vector<int64_t> free = {all - 1};
        std::vector<int64_t> sons = {0};

        auto place = [&](this auto& self, size_t index) -> bool {
            if (index == inner.size()) {
                for (size_t at = 0; at < free.size(); at++) {
                    if (free[at] + sons[at] < 2) {
                        return false;
                    }
                }

                return true;
            }

            int64_t size = inner[index];

            for (size_t parent = 0; parent < index; parent++) {
                if (free[parent] < size) {
                    continue;
                }

                free[parent] -= size;
                sons[parent]++;
                free.push_back(size - 1);
                sons.push_back(0);

                if (self(index + 1)) {
                    return true;
                }

                free.pop_back();
                sons.pop_back();
                free[parent] += size;
                sons[parent]--;
            }

            return false;
        };

        return place(1);
    }
};
