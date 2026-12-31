use shared::read_int;

fn main() {
    let a = read_int();
    let b = read_int();
    let c = read_int();
    let d = read_int();
    println!("{}", ((a ^ b) & (c | d)) ^ ((b & c) | (a ^ d)));
}
