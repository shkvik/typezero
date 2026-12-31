use shared::read_int;
use std::collections::HashSet;

fn main() {
    let mut angles = HashSet::from([0]);

    for _ in 0..read_int() {
        let own = read_int();
        angles = angles.iter().flat_map(|angle| [(angle + own) % 360, (angle - own + 360) % 360]).collect();
    }

    println!("{}", if angles.contains(&0) { "YES" } else { "NO" });
}
