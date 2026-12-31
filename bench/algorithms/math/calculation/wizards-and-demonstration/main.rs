use shared::read_triple;

fn main() {
    let (people, wizards, percent) = read_triple();
    println!("{}", ((people * percent + 99) / 100 - wizards).max(0));
}
