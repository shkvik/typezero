use shared::{read_int, read_pair};

fn main() {
    read_int();
    let (queen, from, to) = (read_pair(), read_pair(), read_pair());
    let is_safe = (from.0 < queen.0) == (to.0 < queen.0) && (from.1 < queen.1) == (to.1 < queen.1);
    println!("{}", if is_safe { "YES" } else { "NO" });
}
