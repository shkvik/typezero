use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let from = numbers[0].max(numbers[2]);
    let to = numbers[1].min(numbers[3]);
    let busy = if (from..=to).contains(&numbers[4]) { 1 } else { 0 };
    println!("{}", (to - from + 1 - busy).max(0));
}
