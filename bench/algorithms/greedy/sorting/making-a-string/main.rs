use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut limits = read_ints();
    limits.sort();
    let mut length = 0;
    let mut last = i64::MAX;

    for limit in limits.iter().rev() {
        last = (last - 1).min(*limit).max(0);
        length += last;
    }

    println!("{length}");
}
