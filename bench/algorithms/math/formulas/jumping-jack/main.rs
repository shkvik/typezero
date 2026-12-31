use shared::read_int;

fn main() {
    let goal = read_int().abs();
    let mut place = 0;
    let mut jumps = 0;

    while place < goal || (place - goal) % 2 != 0 {
        jumps += 1;
        place += jumps;
    }

    println!("{jumps}");
}
