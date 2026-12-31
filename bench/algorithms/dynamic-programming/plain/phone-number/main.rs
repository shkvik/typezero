use shared::read_text;

fn main() {
    let digits: Vec<usize> = read_text().trim().bytes().map(|digit| (digit - b'0') as usize).collect();
    let mut ways = [1i64; 10];

    for digit in &digits[1..] {
        let mut next = [0; 10];

        for (last, count) in ways.iter().enumerate() {
            let sum = digit + last;
            next[sum / 2] += count;

            if sum % 2 == 1 {
                next[sum / 2 + 1] += count;
            }
        }

        ways = next;
    }

    let is_own = digits.windows(2).all(|pair| pair[0].abs_diff(pair[1]) <= 1);
    println!("{}", ways.iter().sum::<i64>() - is_own as i64);
}
