use shared::read_triple;

const DIRECT: usize = 16;
const MANY: i64 = 2_000_000_000_000_000_000;

fn occurrences(text: &str, part: &str) -> i64 {
    (0..text.len()).filter(|place| text[*place..].starts_with(part)).count() as i64
}

fn count(words: &[String], number: usize, part: &str) -> i64 {
    let direct: Vec<i64> = words.iter().map(|word| occurrences(word, part)).collect();

    if number <= DIRECT {
        return direct[number];
    }

    let cross = [0, 1].map(|shift| {
        let place = DIRECT - shift;
        direct[place] - direct[place - 1] - direct[place - 2]
    });

    let mut before = direct[DIRECT - 1];
    let mut last = direct[DIRECT];

    for index in 1..=number - DIRECT {
        let next = before + last + cross[index % 2];
        before = last;
        last = next.min(MANY);
    }

    last
}

fn main() {
    let (number, order, limit) = read_triple();
    let mut words = vec![String::from("0"), String::from("1")];

    while words.len() <= DIRECT {
        words.push(format!("{}{}", words[words.len() - 2], words[words.len() - 1]));
    }

    let whole = &words[DIRECT.min(number as usize)];
    let mut rest = order;
    let mut result = String::new();

    while result.len() < limit as usize {
        if !result.is_empty() && whole.ends_with(&result) {
            rest -= 1;

            if rest == 0 {
                break;
            }
        }

        let zeros = count(&words, number as usize, &format!("{result}0"));

        if rest <= zeros {
            result.push('0');
        } else {
            rest -= zeros;
            result.push('1');
        }
    }

    println!("{result}");
}
