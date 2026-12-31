use shared::read_ints;

fn main() {
    let coins: i64 = read_ints().iter().sum();
    println!("{}", if coins > 0 && coins % 5 == 0 { coins / 5 } else { -1 });
}
