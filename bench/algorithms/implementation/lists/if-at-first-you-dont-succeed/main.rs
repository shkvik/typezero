use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (first, second, both, group) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let passed = first + second - both;
    let is_fine = both <= first.min(second) && passed < group;
    println!("{}", if is_fine { group - passed } else { -1 });
}
