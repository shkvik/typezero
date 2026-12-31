use shared::read_pair;

const ANSWERS: [&str; 6] = ["1/1", "5/6", "2/3", "1/2", "1/3", "1/6"];

fn main() {
    let (first, second) = read_pair();
    println!("{}", ANSWERS[first.max(second) as usize - 1]);
}
