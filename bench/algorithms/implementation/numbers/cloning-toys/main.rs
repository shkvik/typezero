use shared::read_pair;

fn main() {
    let (copies, originals) = read_pair();
    let extra = copies - originals + 1;
    let is_possible = originals > 0 && extra >= 0 && extra % 2 == 0 && (originals > 1 || extra == 0);
    println!("{}", if is_possible { "Yes" } else { "No" });
}
