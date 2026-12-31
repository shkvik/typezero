use shared::{read_ints, read_pair};

const FAR: i64 = 1000;

fn main() {
    let (rows, columns) = read_pair();
    let columns = columns as usize;
    let shoes: Vec<i64> = (0..rows).flat_map(|_| read_ints()).collect();
    // The least changes by the set of the taken places among the next ones, one for each column.
    let mut costs = vec![FAR; 1 << columns];
    costs[0] = 0;

    for (cell, shoe) in shoes.iter().enumerate() {
        let column = cell % columns;
        let bit = 1 << column;
        let mut next = vec![FAR; costs.len()];

        for (mask, cost) in costs.iter().enumerate().filter(|(_, cost)| **cost < FAR) {
            if mask & bit != 0 {
                next[mask ^ bit] = next[mask ^ bit].min(*cost);
                continue;
            }
            if cell + columns < shoes.len() {
                let own = cost + (shoes[cell + columns] != *shoe) as i64;
                next[mask | bit] = next[mask | bit].min(own);
            }
            if column + 1 < columns && mask & (2 * bit) == 0 {
                let own = cost + (shoes[cell + 1] != *shoe) as i64;
                next[mask | 2 * bit] = next[mask | 2 * bit].min(own);
            }
        }

        costs = next;
    }

    println!("{}", costs[0]);
}
