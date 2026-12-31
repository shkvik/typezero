use shared::read_int;
use std::collections::HashSet;

fn main() {
    let length = read_int();
    let mut members = HashSet::new();
    let (mut now, mut next) = (1, 1);

    while now <= length {
        members.insert(now);
        (now, next) = (next, now + next);
    }

    let name: String = (1..=length).map(|place| if members.contains(&place) { 'O' } else { 'o' }).collect();
    println!("{name}");
}
