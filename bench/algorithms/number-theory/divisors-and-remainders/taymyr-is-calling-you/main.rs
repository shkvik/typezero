use shared::read_triple;

fn main() {
    let (calls, artists, day) = read_triple();
    println!("{}", (1..=day).filter(|minute| minute % calls == 0 && minute % artists == 0).count());
}
