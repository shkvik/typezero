use shared::read_ints;

fn main() {
    let bags = read_ints();
    let total: i64 = bags.iter().sum();
    let part =
        |mask: usize| -> i64 { (0..4).filter(|index| mask >> index & 1 == 1).map(|index| bags[index]).sum() };
    println!("{}", if (0..16).any(|mask| 2 * part(mask) == total) { "YES" } else { "NO" });
}
