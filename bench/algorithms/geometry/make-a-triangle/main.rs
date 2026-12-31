use shared::read_ints;

fn main() {
    let mut sides = read_ints();
    sides.sort();
    println!("{}", (sides[2] - sides[0] - sides[1] + 1).max(0));
}
