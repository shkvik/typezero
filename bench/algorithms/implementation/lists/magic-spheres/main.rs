use shared::read_ints;

fn main() {
    let gaps: Vec<i64> = read_ints().iter().zip(read_ints()).map(|(have, needed)| have - needed).collect();
    let extra: i64 = gaps.iter().map(|gap| gap.max(&0) / 2).sum();
    let missing: i64 = gaps.iter().map(|gap| (-gap).max(0)).sum();
    println!("{}", if extra >= missing { "Yes" } else { "No" });
}
