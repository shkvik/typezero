use shared::read_triple;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (size, value, place) = read_triple();
    let mut less = value - 1;
    let mut greater = size - value;
    let mut ways = 1;
    let (mut left, mut right) = (0, size);

    while left < right {
        let middle = (left + right) / 2;

        if middle > place {
            ways = ways * greater.max(0) % MODULO;
            greater -= 1;
            right = middle;
            continue;
        }
        if middle < place {
            ways = ways * less.max(0) % MODULO;
            less -= 1;
        }

        left = middle + 1;
    }

    for count in 1..=less + greater {
        ways = ways * count % MODULO;
    }

    println!("{ways}");
}
