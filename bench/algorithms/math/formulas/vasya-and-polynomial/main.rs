use shared::read_triple;

fn is_solved(point: i64, value: i64, twice: i64) -> bool {
    if value < 2 || twice < value {
        return false;
    }

    let mut sum = 0;
    let mut scale = 1;
    let mut is_large = false;
    let mut rest = twice;

    while rest > 0 {
        let digit = rest % value;

        if digit > 0 {
            if is_large || digit > (value - sum) / scale {
                return false;
            }

            sum += digit * scale;
        }
        if is_large || scale > value / point {
            is_large = true;
        } else {
            scale *= point;
        }

        rest /= value;
    }

    sum == value
}

fn is_power(value: i64, twice: i64) -> bool {
    if value < 2 {
        return false;
    }

    let mut rest = twice;
    let mut count = 0;

    while rest % value == 0 {
        rest /= value;
        count += 1;
    }

    rest == 1 && count >= 2
}

fn main() {
    let (point, value, twice) = read_triple();

    if value == 1 && point == 1 {
        println!("{}", if twice == 1 { "inf" } else { "0" });

        return;
    }

    let ways = [value == twice, is_solved(point, value, twice), point == 1 && is_power(value, twice)];
    println!("{}", ways.iter().filter(|way| **way).count());
}
