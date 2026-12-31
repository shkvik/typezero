use shared::read_triple;

fn main() {
    let (sasha, masha, price) = read_triple();
    let first = sasha % price;
    let second = masha % price;
    let gift = if first + second >= price { price - first.max(second) } else { 0 };
    println!("{} {}", (sasha + masha) / price, gift);
}
