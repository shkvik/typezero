use shared::read_ints;

fn main() {
    let mut sticks = read_ints();
    sticks.sort();
    let legs = sticks[2];

    if sticks.iter().filter(|length| **length == legs).count() < 4 {
        println!("Alien");

        return;
    }

    let rest: Vec<i64> = sticks.iter().copied().filter(|length| *length != legs).collect();
    println!(
        "{}",
        if rest.is_empty() || (rest.len() == 2 && rest[0] == rest[1]) { "Elephant" } else { "Bear" }
    );
}
