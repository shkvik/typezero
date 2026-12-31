use shared::read_pair;

fn main() {
    let (size, modulo) = read_pair();
    let size = size as usize;
    let mut sums = vec![0; size + 2];
    let mut ways = 1i64;
    sums[size] = 1;

    for cell in (1..size).rev() {
        ways = sums[cell + 1];

        for factor in 2..=size / cell {
            ways += sums[factor * cell] - sums[size.min(factor * cell + factor - 1) + 1];
        }

        ways = ways.rem_euclid(modulo);
        sums[cell] = (sums[cell + 1] + ways) % modulo;
    }

    println!("{ways}");
}
