use shared::read_pair;

fn pairs(sum: i64, xor: i64) -> i64 {
    let both = sum - xor;

    if both < 0 || both % 2 == 1 || both / 2 & xor != 0 {
        return 0;
    }

    (1 << xor.count_ones()) - if both == 0 { 2 } else { 0 }
}

fn main() {
    let (sum, xor) = read_pair();
    println!("{}", pairs(sum, xor));
}
