use shared::read_triple;

fn main() {
    let (price, money, bananas) = read_triple();
    println!("{}", (price * bananas * (bananas + 1) / 2 - money).max(0));
}
