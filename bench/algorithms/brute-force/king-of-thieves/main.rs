use shared::{read_int, read_text};

fn main() {
    read_int();
    let level = read_text().into_bytes();
    let mut is_good = false;

    for start in 0..level.len() {
        for step in 1..=(level.len() - 1 - start) / 4 {
            is_good |= (0..5).all(|index| level[start + index * step] == b'*');
        }
    }

    println!("{}", if is_good { "yes" } else { "no" });
}
