#include "../../../shared/shared.hpp"

using namespace std;

struct Exam {
    int64_t start;
    int64_t day;
    int64_t needed;
    int64_t number;
};

int main() {
    int64_t days, size;
    cin >> days >> size;
    vector<int64_t> plan(days + 1);
    vector<Exam> exams(size);

    for (int64_t index = 0; index < size; index++) {
        Exam& exam = exams[index];
        cin >> exam.start >> exam.day >> exam.needed;
        exam.number = index + 1;
        plan[exam.day] = size + 1;
    }

    ranges::sort(exams, {}, &Exam::day);

    for (int64_t today = 1; today <= days; today++) {
        if (plan[today] != 0) {
            continue;
        }

        auto suits = [&](const Exam& exam) {
            return exam.start <= today && today < exam.day && exam.needed > 0;
        };

        auto found = ranges::find_if(exams, suits);

        if (found != exams.end()) {
            plan[today] = found->number;
            found->needed--;
        }
    }
    if (ranges::any_of(exams, [](const Exam& exam) { return exam.needed > 0; })) {
        cout << "-1\n";

        return 0;
    }

    for (int64_t today = 1; today <= days; today++) {
        cout << plan[today] << ' ';
    }
}
