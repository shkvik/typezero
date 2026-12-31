use shared::read_pair;

fn main() {
    let (problems, road) = read_pair();
    let solved = (1..=problems).take_while(|solved| 5 * solved * (solved + 1) / 2 <= 240 - road);
    println!("{}", solved.count());
}
