use shared::read_ints;

fn main() {
    let scores = read_ints();
    let total: i64 = scores.iter().sum();
    let mut is_possible = false;

    for mask in 0..64u32 {
        if mask.count_ones() == 3 {
            let team: i64 = (0..6).filter(|index| mask >> index & 1 == 1).map(|index| scores[index]).sum();
            is_possible |= 2 * team == total;
        }
    }

    println!("{}", if is_possible { "YES" } else { "NO" });
}
