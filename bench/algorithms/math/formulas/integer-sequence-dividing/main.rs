use shared::read_int;

fn main() {
    println!("{}", if matches!(read_int() % 4, 1 | 2) { 1 } else { 0 });
}
