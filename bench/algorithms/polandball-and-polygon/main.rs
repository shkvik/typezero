pub struct Solution;

impl Solution {
    pub fn count_sections(count: i64, step: i64) -> Vec<i64> {
        fn add(sums: &mut Vec<i64>, place: i64) {
            let mut at = place;

            while at < sums.len() as i64 {
                sums[at as usize] += 1;
                at += at & -at;
            }
        }

        fn up_to(sums: &Vec<i64>, place: i64) -> i64 {
            let mut total = 0;
            let mut at = place;

            while at > 0 {
                total += sums[at as usize];
                at -= at & -at;
            }

            total
        }

        let shift = step.min(count - step);
        let mut sums = vec![0; count as usize + 1];
        let mut answers = Vec::new();
        let mut sections = 1;
        let mut from = 1;

        for _ in 0..count {
            let mut to = from + shift;
            let crossed;

            if to > count {
                to -= count;
                crossed = up_to(&sums, count) - up_to(&sums, from) + up_to(&sums, to - 1);
            } else {
                crossed = up_to(&sums, to - 1) - up_to(&sums, from);
            }

            sections += crossed + 1;
            answers.push(sections);
            add(&mut sums, from);
            add(&mut sums, to);
            from = to;
        }

        answers
    }
}
