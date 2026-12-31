use shared::read_pair;

fn main() {
    let (size, value) = read_pair();
    println!("{}", (1..=size).filter(|row| value % row == 0 && value / row <= size).count());
}
