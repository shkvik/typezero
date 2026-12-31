use shared::read_ints;

const MODULO: i64 = 998_244_353;

fn main() {
    let numbers = read_ints();
    let (size, x, y, m, k) = (numbers[0], numbers[2], numbers[3], numbers[4], numbers[5] as usize);
    let mut value = numbers[1];
    let mut sums = vec![0; k + 1];
    let mut result = 0;

    for index in 1..=size {
        for level in (1..=k).rev() {
            let added = sums[level] + sums[level - 1] + if level == 1 { value } else { 0 };
            sums[level] = added % MODULO;
        }

        sums[0] = (sums[0] + value) % MODULO;
        result ^= sums[k] * index;
        value = (value * x + y) % m;
    }

    println!("{result}");
}
