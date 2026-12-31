use shared::read_pair;

fn is_comfortable(girl: i64, boy: i64) -> bool {
    boy >= girl - 1 && boy <= 2 * (girl + 1)
}

fn main() {
    let (girl_left, girl_right) = read_pair();
    let (boy_left, boy_right) = read_pair();
    let is_good = is_comfortable(girl_left, boy_right) || is_comfortable(girl_right, boy_left);
    println!("{}", if is_good { "YES" } else { "NO" });
}
