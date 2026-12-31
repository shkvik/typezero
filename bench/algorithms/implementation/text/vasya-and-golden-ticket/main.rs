use shared::{read_int, read_text};

fn is_lucky(digits: &[i64], wanted: i64) -> bool {
    let mut sum = 0;
    let mut parts = 0;

    for digit in digits {
        sum += digit;

        if sum == wanted {
            sum = 0;
            parts += 1;
        } else if sum > wanted {
            return false;
        }
    }

    sum == 0 && parts >= 2
}

fn main() {
    read_int();
    let digits: Vec<i64> = read_text().bytes().map(|digit| (digit - b'0') as i64).collect();
    println!("{}", if (0..=900).any(|wanted| is_lucky(&digits, wanted)) { "YES" } else { "NO" });
}
