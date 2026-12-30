pub struct Solution;

impl Solution {
    pub fn max_teams(experienced: i64, newbies: i64) -> i64 {
        let by_three = (experienced + newbies) / 3;

        experienced.min(newbies).min(by_three)
    }
}
