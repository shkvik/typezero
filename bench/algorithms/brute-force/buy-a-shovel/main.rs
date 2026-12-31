use shared::read_pair;

fn main() {
    let (price, coin) = read_pair();
    let count = (1..).find(|count| count * price % 10 == 0 || count * price % 10 == coin);
    println!("{}", count.unwrap());
}
