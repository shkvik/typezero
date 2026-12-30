use std::collections::HashMap;

pub struct Solution;

impl Solution {
    pub fn count_strings(length: i64, operations: Vec<Vec<String>>) -> i64 {
        let mut ways: HashMap<&str, i64> = HashMap::from([("a", 1)]);

        for _ in 1..length {
            let mut next: HashMap<&str, i64> = HashMap::new();

            for operation in &operations {
                let first = &operation[0][..1];
                let known = next.get(first).copied().unwrap_or(0);
                let added = ways.get(operation[1].as_str()).copied().unwrap_or(0);

                next.insert(first, known + added);
            }

            ways = next;
        }

        ways.values().sum()
    }
}
