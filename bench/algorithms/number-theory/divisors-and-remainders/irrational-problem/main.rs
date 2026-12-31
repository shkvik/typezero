use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let smallest = numbers[..4].iter().min().unwrap();
    println!("{}", (numbers[5].min(smallest - 1) - numbers[4] + 1).max(0));
}
