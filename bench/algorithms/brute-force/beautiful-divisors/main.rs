use shared::read_int;

fn main() {
    let number = read_int();
    let divisors = (1..=10).map(|size| ((1 << size) - 1) << (size - 1));
    println!("{}", divisors.filter(|divisor| number % divisor == 0).max().unwrap());
}
