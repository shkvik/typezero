use shared::read_pair;

fn main() {
    let (largest, sum) = read_pair();
    println!("{}", (sum + largest - 1) / largest);
}
