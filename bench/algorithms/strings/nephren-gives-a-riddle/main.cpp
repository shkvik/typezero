#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

class Solution {
public:
    std::string findLetters(const std::vector<std::vector<int64_t>>& questions) {
        constexpr std::string_view zero =
            "What are you doing at the end of the world? Are you busy? Will you save us?";
        constexpr std::string_view head = "What are you doing while sending \"";
        constexpr std::string_view middle = "\"? Are you busy? Will you send \"";
        constexpr std::string_view tail = "\"?";
        constexpr int64_t most = 1'000'000'000'000'000'000;
        constexpr int64_t headSize = head.size();
        constexpr int64_t middleSize = middle.size();
        constexpr int64_t tailSize = tail.size();

        int64_t length = zero.size();
        std::vector<int64_t> lengths = {length};
        std::string answer;

        while (length < most) {
            length = length * 2 + headSize + middleSize + tailSize;
            lengths.push_back(length);
        }

        auto lengthOf = [&](int64_t level) {
            return level < static_cast<int64_t>(lengths.size()) ? lengths[level] : most;
        };

        auto letterAt = [&](int64_t level, int64_t at) {
            if (at >= lengthOf(level)) {
                return '.';
            }

            while (level > 0) {
                if (at < headSize) {
                    return head[at];
                }

                level--;
                at -= headSize;

                int64_t inner = lengthOf(level);
                if (at < inner) {
                    continue;
                }

                at -= inner;

                if (at < middleSize) {
                    return middle[at];
                }

                at -= middleSize;

                if (at >= inner) {
                    return tail[at - inner];
                }
            }

            return zero[at];
        };

        for (const auto& question : questions) {
            answer += letterAt(question[0], question[1] - 1);
        }

        return answer;
    }
};
