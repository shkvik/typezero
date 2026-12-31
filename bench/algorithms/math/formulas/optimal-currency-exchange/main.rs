use shared::read_int;

fn main() {
    let rubles = read_int();
    let dollar = read_int();
    let euro = 5 * read_int();
    let best = (0..=rubles / euro).map(|bills| (rubles - bills * euro) % dollar).min();
    println!("{}", best.unwrap());
}
