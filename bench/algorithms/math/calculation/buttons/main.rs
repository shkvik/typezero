use shared::read_int;

fn main() {
    let buttons = read_int();
    println!("{}", (1..=buttons).map(|place| (buttons - place) * place + 1).sum::<i64>());
}
