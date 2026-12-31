use shared::{read_int, read_text};

fn main() {
    read_int();
    let days = read_text();
    println!("{}", if days.starts_with('S') && days.ends_with('F') { "YES" } else { "NO" });
}
