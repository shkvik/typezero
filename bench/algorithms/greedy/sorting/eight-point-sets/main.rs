use shared::read_pair;
use std::collections::{BTreeSet, HashSet};

fn main() {
    let points: Vec<(i64, i64)> = (0..8).map(|_| read_pair()).collect();
    let different: HashSet<&(i64, i64)> = points.iter().collect();
    let rows: BTreeSet<i64> = points.iter().map(|(x, _)| *x).collect();
    let columns: BTreeSet<i64> = points.iter().map(|(_, y)| *y).collect();
    let is_grid = different.len() == 8 && rows.len() == 3 && columns.len() == 3;
    let middle = (rows.iter().nth(1), columns.iter().nth(1));
    let has_middle = points.iter().any(|(x, y)| (Some(x), Some(y)) == middle);
    println!("{}", if is_grid && !has_middle { "respectable" } else { "ugly" });
}
