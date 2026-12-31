use shared::read_ints;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let numbers = read_ints();
    let (divisor, multiple) = (numbers[2], numbers[3]);
    let range = numbers[0]..=numbers[1];
    let mut pairs = 0;
    let product = if multiple % divisor == 0 { multiple / divisor } else { 0 };
    let mut a = 1;

    while a * a <= product {
        let b = product / a;
        let is_inside = range.contains(&(a * divisor)) && range.contains(&(b * divisor));

        if product % a == 0 && is_inside && common(a, b) == 1 {
            pairs += if a == b { 1 } else { 2 };
        }

        a += 1;
    }

    println!("{pairs}");
}
