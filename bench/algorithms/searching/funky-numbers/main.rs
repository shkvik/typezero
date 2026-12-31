use shared::read_int;
use std::collections::HashSet;

fn main() {
    let number = read_int();
    let triangular: HashSet<i64> =
        (1..).map(|row| row * (row + 1) / 2).take_while(|one| *one < number).collect();
    let is_funky = triangular.iter().any(|one| triangular.contains(&(number - one)));
    println!("{}", if is_funky { "YES" } else { "NO" });
}
