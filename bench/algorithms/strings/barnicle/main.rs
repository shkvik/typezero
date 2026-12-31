use shared::read_text;

fn main() {
    let text = read_text();
    let (number, exponent) = text.split_once('e').unwrap();
    let (whole, fraction) = number.split_once('.').unwrap();
    let shift: usize = exponent.parse().unwrap();
    let digits = format!("{fraction:0<shift$}");
    let left = format!("{}{}", whole, &digits[..shift]);
    let left = left.trim_start_matches('0');
    let right = digits[shift..].trim_end_matches('0');
    print!("{}", if left.is_empty() { "0" } else { left });
    println!("{}{}", if right.is_empty() { "" } else { "." }, right);
}
