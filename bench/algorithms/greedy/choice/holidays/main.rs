use shared::read_int;

fn main() {
    let days = read_int();
    let weeks = days / 7;
    let rest = days % 7;
    println!("{} {}", 2 * weeks + (rest - 5).max(0), 2 * weeks + rest.min(2));
}
