use shared::read_triple;

fn main() {
    let (start, period, time) = read_triple();
    let passed = time - start;
    let is_barking = passed == 0 || (passed >= period && passed % period <= 1);
    println!("{}", if is_barking { "YES" } else { "NO" });
}
