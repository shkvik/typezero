use shared::read_int;

fn main() {
    let rubles = read_int();
    let plastic = read_int();
    let glass = read_int();
    let spent = glass - read_int();
    let mut left = rubles;
    let mut liters = 0;

    if spent <= plastic && left >= glass {
        liters = (left - glass) / spent + 1;
        left -= liters * spent;
    }

    println!("{}", liters + left / plastic);
}
