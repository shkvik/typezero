use shared::read_triple;

fn main() {
    let (breakfasts, dinners, suppers) = read_triple();
    let most = breakfasts.max(dinners).max(suppers);
    let missed: i64 = [breakfasts, dinners, suppers].iter().map(|count| (most - 1 - count).max(0)).sum();
    println!("{missed}");
}
