use shared::read_triple;

fn main() {
    let (count, wave, time) = read_triple();
    println!("{}", time.min(wave).min(count + wave - time));
}
