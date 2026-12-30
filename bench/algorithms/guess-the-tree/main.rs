pub struct Solution;

impl Solution {
    pub fn can_build_tree(sizes: Vec<i64>) -> bool {
        fn place(inner: &Vec<i64>, free: &mut Vec<i64>, sons: &mut Vec<i64>, index: usize) -> bool {
            if index == inner.len() {
                return free
                    .iter()
                    .zip(sons.iter())
                    .all(|(places, sons)| places + sons >= 2);
            }

            let size = inner[index];

            for parent in 0..index {
                if free[parent] < size {
                    continue;
                }

                free[parent] -= size;
                sons[parent] += 1;
                free.push(size - 1);
                sons.push(0);

                if place(inner, free, sons, index + 1) {
                    return true;
                }

                free.pop();
                sons.pop();
                free[parent] += size;
                sons[parent] -= 1;
            }

            false
        }

        let all = sizes.len() as i64;
        let mut inner: Vec<i64> = sizes.into_iter().filter(|size| *size > 1).collect();
        let leaves = all - inner.len() as i64;

        if all == 1 {
            return leaves == 1;
        }

        inner.sort_by(|first, second| second.cmp(first));

        if leaves <= inner.len() as i64 || inner.first() != Some(&all) {
            return false;
        }

        place(&inner, &mut vec![all - 1], &mut vec![0], 1)
    }
}
