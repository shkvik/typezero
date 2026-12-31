use shared::read_ints;

fn main() {
    let sides = read_ints();
    println!("{}", 2 * (sides[0] + sides[1] + sides[3]) + 4);
}
