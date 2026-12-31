use shared::read_int;

fn main() {
    let value = (1..=read_int()).fold(1i64, |value, index| if index == 13 { 8092 } else { 2 * value });
    println!("{value}");
}
