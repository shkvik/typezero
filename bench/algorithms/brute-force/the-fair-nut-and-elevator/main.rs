use shared::{read_int, read_ints};

fn main() {
    read_int();
    let trips: i64 = read_ints().iter().zip(0..).map(|(count, floor)| count * floor).sum();
    println!("{}", 4 * trips);
}
