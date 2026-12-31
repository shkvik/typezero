use shared::read_ints;

fn main() {
    let mut sticks = read_ints();
    sticks.sort();
    let best = sticks.windows(3).map(|three| three[0] + three[1] - three[2]).max().unwrap();
    println!(
        "{}",
        if best > 0 {
            "TRIANGLE"
        } else if best == 0 {
            "SEGMENT"
        } else {
            "IMPOSSIBLE"
        }
    );
}
