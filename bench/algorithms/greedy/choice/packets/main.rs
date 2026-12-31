use shared::read_int;

fn main() {
    println!("{}", 64 - read_int().leading_zeros());
}
