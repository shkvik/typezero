#include <cstdint>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

class Solution {
public:
    int64_t countStrings(int64_t length, const std::vector<std::vector<std::string>>& operations) {
        std::unordered_map<std::string_view, int64_t> ways = {{"a", 1}};
        int64_t total = 0;

        for (int64_t size = 1; size < length; size++) {
            std::unordered_map<std::string_view, int64_t> next;

            for (const auto& operation : operations) {
                std::string_view first = std::string_view(operation[0]).substr(0, 1);
                auto known = ways.find(operation[1]);

                next[first] += known == ways.end() ? 0 : known->second;
            }

            ways = std::move(next);
        }

        for (const auto& [first, count] : ways) {
            total += count;
        }

        return total;
    }
};
