use shared::read_int;

fn main() {
    let inches = (read_int() + 1) / 3;
    println!("{} {}", inches / 12, inches % 12);
}
