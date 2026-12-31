use shared::read_int;

fn main() {
    let length = read_int();
    println!("{}", if length % 2 == 0 { 1i64 << (length / 2) } else { 0 });
}
