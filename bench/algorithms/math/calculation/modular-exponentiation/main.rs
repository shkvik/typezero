use shared::read_int;

fn main() {
    let exponent = read_int();
    let number = read_int();
    println!("{}", if exponent > 30 { number } else { number & ((1 << exponent) - 1) });
}
