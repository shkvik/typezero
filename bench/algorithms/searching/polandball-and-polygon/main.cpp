#include <algorithm>
#include <cstdint>
#include <vector>

class Solution {
public:
    std::vector<int64_t> countSections(int64_t count, int64_t step) {
        int64_t shift = std::min(step, count - step);
        std::vector<int64_t> sums(count + 1);
        std::vector<int64_t> answers;
        int64_t sections = 1;
        int64_t from = 1;

        auto add = [&](int64_t place) {
            for (int64_t at = place; at <= count; at += at & -at) {
                sums[at]++;
            }
        };

        auto upTo = [&](int64_t place) {
            int64_t total = 0;

            for (int64_t at = place; at > 0; at -= at & -at) {
                total += sums[at];
            }

            return total;
        };

        for (int64_t index = 0; index < count; index++) {
            int64_t to = from + shift;
            int64_t crossed = 0;

            if (to > count) {
                to -= count;
                crossed = upTo(count) - upTo(from) + upTo(to - 1);
            } else {
                crossed = upTo(to - 1) - upTo(from);
            }

            sections += crossed + 1;
            answers.push_back(sections);
            add(from);
            add(to);
            from = to;
        }

        return answers;
    }
};
