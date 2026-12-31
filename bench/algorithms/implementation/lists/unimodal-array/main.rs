use shared::{read_int, read_ints};

fn main() {
    read_int();
    let numbers = read_ints();
    let signs: Vec<i64> = numbers.windows(2).map(|pair| (pair[1] - pair[0]).signum()).collect();
    println!("{}", if signs.windows(2).all(|pair| pair[1] <= pair[0]) { "YES" } else { "NO" });
}
