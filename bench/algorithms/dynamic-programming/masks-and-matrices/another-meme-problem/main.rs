use shared::read_text;

const MODULO: i64 = 998_244_353;

fn common(a: usize, b: usize) -> usize {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

/// For each last digit the scales of the factor that give it.
fn marks(factor: usize, scales: usize) -> [usize; 10] {
    let mut result = [0; 10];

    for scale in 1..=scales {
        result[factor * scale] |= 1 << (scale - 1);
    }

    result
}

/// The pairs with one ratio, digit after digit from the last one.
fn fractions(digits: &[usize], x: usize, y: usize) -> i64 {
    let scales = 9 / y;
    let masks = 1 << scales;
    let (marks_x, marks_y) = (marks(x, scales), marks(y, scales));
    let cells = x * y * masks * masks * 2;
    let mut ways = vec![0; cells];
    ways[0] = 1;

    for limit in digits.iter().rev() {
        let mut next = vec![0; cells];

        for (cell, count) in ways.iter().enumerate().filter(|(_, count)| **count != 0) {
            let (is_over, rest) = (cell % 2, cell / 2);
            let (mask_y, rest) = (rest % masks, rest / masks);
            let (mask_x, rest) = (rest % masks, rest / masks);
            let (carry_y, carry_x) = (rest % y, rest / y);

            for digit in 0..10 {
                let own_x = carry_x + digit * x;
                let own_y = carry_y + digit * y;
                let next_x = mask_x | marks_x[own_x % 10];
                let next_y = mask_y | marks_y[own_y % 10];
                let over = if own_y % 10 == *limit { is_over } else { (own_y % 10 > *limit) as usize };
                let place = (((own_x / 10 * y + own_y / 10) * masks + next_x) * masks + next_y) * 2 + over;
                next[place] = (next[place] + count) % MODULO;
            }
        }

        ways = next;
    }

    let mut total = 0;

    for mask_x in 0..masks {
        for mask_y in (0..masks).filter(|mask_y| mask_x & mask_y != 0) {
            total += ways[(mask_x * masks + mask_y) * 2];
        }
    }

    total % MODULO
}

fn main() {
    let digits: Vec<usize> = read_text().trim().bytes().map(|digit| (digit - b'0') as usize).collect();
    let mut total = digits.iter().fold(0, |total, digit| (total * 10 + *digit as i64) % MODULO);

    for y in 2..=9 {
        for x in (1..y).filter(|x| common(*x, y) == 1) {
            total = (total + 2 * fractions(&digits, x, y)) % MODULO;
        }
    }

    println!("{total}");
}
