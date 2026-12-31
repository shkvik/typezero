use shared::read_triple;

fn main() {
    let (divisor, from, to) = read_triple();
    println!("{}", to.div_euclid(divisor) - (from - 1).div_euclid(divisor));
}
