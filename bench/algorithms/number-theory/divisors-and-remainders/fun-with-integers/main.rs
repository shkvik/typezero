use shared::read_int;

fn main() {
    let limit = read_int();
    let score: i64 = (2..=limit / 2).map(|factor| factor * (limit / factor - 1)).sum();
    println!("{}", 4 * score);
}
