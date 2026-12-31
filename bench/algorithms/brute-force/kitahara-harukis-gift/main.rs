use shared::{read_int, read_ints};

fn main() {
    read_int();
    let apples = read_ints();
    let small = apples.iter().filter(|apple| **apple == 100).count();
    let large = apples.len() - small;
    let is_fair = small % 2 == 0 && (large % 2 == 0 || small > 0);
    println!("{}", if is_fair { "YES" } else { "NO" });
}
