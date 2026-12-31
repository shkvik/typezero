use shared::{power, read_triple};

fn free(length: i64, part: i64) -> i64 {
    if part == 1 || part > length {
        length
    } else if part == length {
        (length + 1) / 2
    } else {
        part % 2 + 1
    }
}

fn main() {
    let (length, letters, part) = read_triple();
    println!("{}", power(letters, free(length, part), 1_000_000_007));
}
