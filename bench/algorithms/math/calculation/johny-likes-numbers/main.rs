use shared::read_pair;

fn main() {
    let (number, divisor) = read_pair();
    println!("{}", (number / divisor + 1) * divisor);
}
