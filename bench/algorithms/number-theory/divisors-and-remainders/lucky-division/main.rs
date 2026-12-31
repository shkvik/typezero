use shared::read_int;

const LUCKY: [i64; 14] = [4, 7, 44, 47, 74, 77, 444, 447, 474, 477, 744, 747, 774, 777];

fn main() {
    let number = read_int();
    println!("{}", if LUCKY.iter().any(|lucky| number % lucky == 0) { "YES" } else { "NO" });
}
