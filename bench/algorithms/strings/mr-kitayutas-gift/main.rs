use shared::{at, power, read_int, read_text};

const MODULO: i64 = 10007;

type Series = Vec<i64>;

fn product(one: &[i64], other: &[i64]) -> Series {
    let mut result = vec![0; one.len() + other.len() - 1];

    for (i, a) in one.iter().enumerate() {
        if *a != 0 {
            for (j, b) in other.iter().enumerate() {
                result[i + j] = (result[i + j] + a * b) % MODULO;
            }
        }
    }

    result
}

fn powers_of(loops: i64, most: usize) -> Vec<Series> {
    let mut list = vec![vec![1]];

    for step in 0..most {
        list.push(product(&list[step], &[1, MODULO - loops]));
    }

    list
}

fn coefficient(over: Series, under: Series, place: usize) -> i64 {
    let mut top = over;
    let mut bottom = under;
    let mut rest = place;

    while rest > 0 {
        let turn =
            |(index, value): (usize, &i64)| if index % 2 == 0 { *value } else { (MODULO - value) % MODULO };
        let turned: Series = bottom.iter().enumerate().map(turn).collect();
        top = product(&top, &turned).into_iter().skip(rest % 2).step_by(2).collect();
        bottom = product(&bottom, &turned).into_iter().step_by(2).collect();
        rest /= 2;
    }

    at(&top, 0) * power(bottom[0], MODULO - 2, MODULO) % MODULO
}

fn palindromes(counts: &[i64], half: usize, has_end: bool) -> i64 {
    let size = counts.len() - 1;
    let reds = powers_of(24, size);
    let greens = powers_of(25, size / 2 + 1);
    let mut over = vec![0; 2 * size + 5];

    for red in 0..size {
        let count = counts[red] % MODULO;
        let green = (size - red + 1) / 2;

        if count == 0 {
            continue;
        }

        let rest = product(&reds[size - red], &greens[size / 2 + 1 - green]);

        for (index, value) in rest.iter().enumerate() {
            over[red + green + index] = (over[red + green + index] + value * count) % MODULO;
        }
    }

    let mut under = product(&reds[size], &greens[size / 2 + 1]);

    if has_end {
        under = product(&under, &[1, MODULO - 26]);
    }

    coefficient(over, under, half)
}

fn main() {
    let text = read_text().into_bytes();
    let size = text.len();
    let length = size + read_int() as usize;
    let half = (length + 1) / 2;
    let mut paths = vec![vec![vec![0; size + 1]; size]; size];
    let mut ends = vec![0; size + 1];
    let mut pairs = vec![0; size + 1];
    paths[0][size - 1][0] = 1;

    for span in (0..size).rev() {
        for left in 0..size - span {
            let right = left + span;

            for red in 0..size {
                let count = paths[left][right][red] % MODULO;

                if count == 0 {
                    continue;
                }
                if text[left] != text[right] {
                    paths[left + 1][right][red + 1] += count;
                    paths[left][right - 1][red + 1] += count;
                } else if span <= 1 {
                    ends[red] += count;
                    pairs[red] += if span == 1 { count } else { 0 };
                } else {
                    paths[left + 1][right - 1][red] += count;
                }
            }
        }
    }

    let mut answer = palindromes(&ends, half, true);

    if length % 2 == 1 {
        answer = (answer - palindromes(&pairs, half, false) + MODULO) % MODULO;
    }

    println!("{answer}");
}
