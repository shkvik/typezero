use shared::read_pair;

fn main() {
    let (toys, sum) = read_pair();
    let low = (sum - toys).max(1);
    let high = (sum - 1) / 2;
    println!("{}", (high - low + 1).max(0));
}
