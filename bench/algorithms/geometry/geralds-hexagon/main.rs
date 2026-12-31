use shared::read_ints;

fn main() {
    let sides = read_ints();
    let whole = sides[0] + sides[1] + sides[2];
    let corners: i64 = sides.iter().step_by(2).map(|side| side * side).sum();
    println!("{}", whole * whole - corners);
}
