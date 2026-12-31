use shared::{read_int, read_pair};
use std::collections::BTreeSet;

fn main() {
    let mut xs = BTreeSet::new();
    let mut ys = BTreeSet::new();

    for _ in 0..read_int() {
        let (x, y) = read_pair();
        xs.insert(x);
        ys.insert(y);
    }

    let side = |places: &BTreeSet<i64>| places.iter().last().unwrap() - places.iter().next().unwrap();
    println!("{}", if xs.len() == 2 && ys.len() == 2 { side(&xs) * side(&ys) } else { -1 });
}
