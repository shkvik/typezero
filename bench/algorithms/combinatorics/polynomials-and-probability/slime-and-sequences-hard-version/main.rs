use shared::{power, read_int, Factorials, Series};

const MODULO: i64 = 998_244_353;

fn signed(value: i64, index: usize) -> i64 {
    if index % 2 == 0 {
        value
    } else {
        (MODULO - value) % MODULO
    }
}

fn main() {
    let count = read_int();
    let length = count as usize;
    let size = (length + 4).next_power_of_two();
    let factorials = Factorials::new(size as i64 + 4, MODULO);
    let mut inverses = vec![1];

    for index in 1..=size + 4 {
        inverses.push(inverses[index - 1] * power(index as i64, MODULO - 2, MODULO) % MODULO);
    }

    let series = Series::new(2 * size, MODULO);
    let mut slope = Vec::new();
    let mut log = Vec::new();
    let mut bend = Vec::new();

    for index in 0..size {
        let near = factorials.of(index as i64) * inverses[index + 1] % MODULO;
        let next = factorials.of(index as i64 + 1) * inverses[index + 2] % MODULO;
        slope.push(MODULO - inverses[index + 2]);
        log.push(signed(near, index));
        bend.push(signed(next, index + 1));
    }

    let share: Vec<i64> = (0..size).map(|index| signed(1, index)).collect();
    let first = series.inverse(&slope, size);
    let grown = series.power(&log, -count - 1, size);
    let second = series.product(&series.product(&grown, &series.inverse(&bend, size), size), &share, size);
    let mut scaled = Vec::new();

    for place in 0..=length {
        let value = first[place + 1] - second[place + 1] - (place == 0) as i64;
        scaled.push(value.rem_euclid(MODULO) * factorials.of(place as i64) % MODULO);
    }

    scaled.reverse();
    let signs: Vec<i64> = (0..=length).map(|index| signed(inverses[index], index)).collect();
    let moved = series.product(&scaled, &signs, size);
    let all = factorials.of(count);
    let answers: Vec<String> = (0..length)
        .map(|place| (moved[length - place] * inverses[place] % MODULO * all % MODULO).to_string())
        .collect();
    println!("{}", answers.join(" "));
}
