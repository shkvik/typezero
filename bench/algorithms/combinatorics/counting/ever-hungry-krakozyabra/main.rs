use shared::read_words;

/// Looks through the sets of digits that can be left after the noughts.
struct Tails {
    lower: Vec<usize>,
    upper: Vec<usize>,
    digits: [usize; 10],
}

impl Tails {
    fn count(&mut self, digit: usize, left: usize) -> i64 {
        if digit > 9 {
            self.digits[0] = left;

            return (left < self.upper.len() && self.fits(0, true, true)) as i64;
        }

        let mut found = 0;

        for taken in 0..=left {
            self.digits[digit] = taken;
            found += self.count(digit + 1, left - taken);
        }

        found
    }

    fn fits(&mut self, place: usize, is_low: bool, is_high: bool) -> bool {
        if (!is_low && !is_high) || place == self.upper.len() {
            return true;
        }

        let from = if is_low { self.lower[place] } else { 0 };
        let to = if is_high { self.upper[place] } else { 9 };

        for digit in from..=to {
            if self.digits[digit] == 0 {
                continue;
            }

            self.digits[digit] -= 1;
            let is_found = self.fits(place + 1, is_low && digit == from, is_high && digit == to);
            self.digits[digit] += 1;

            if is_found {
                return true;
            }
        }

        false
    }
}

fn main() {
    let words = read_words();
    let digits_of = |text: &str| text.bytes().map(|digit| (digit - b'0') as usize).collect::<Vec<_>>();
    let upper = digits_of(&words[1]);
    let mut lower = vec![0; upper.len() - words[0].len()];
    lower.extend(digits_of(&words[0]));
    let length = upper.len();
    println!("{}", Tails { lower, upper, digits: [0; 10] }.count(1, length));
}
