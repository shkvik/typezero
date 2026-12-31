use shared::read_int;

const MODULO: i64 = 998_244_353;

fn main() {
    let size = read_int();
    let mut taken = vec![1];

    for index in 0..size {
        taken.push(taken[index as usize] * (size - index) % MODULO);
    }

    let all = taken[size as usize];
    let length = all * size % MODULO;
    let half = (MODULO + 1) / 2;
    let mut answer = length * (length + 1) % MODULO * half % MODULO;
    let mut counts = Vec::new();

    for common in 0..size - 1 {
        let place = common as usize;
        let before = if common > 0 { 2 * taken[place - 1] } else { 0 };
        let count = (taken[place + 1] - taken[place] + before + MODULO) % MODULO;
        counts.push(count);
        answer -= common * count % MODULO;
    }

    answer -= (size - 1) * all % MODULO;

    for (index, count) in (0..).zip(counts) {
        let own = all - count - if index == 0 { 1 } else { 0 } + MODULO;
        answer -= (size + index) * (own % MODULO) % MODULO;
    }

    println!("{}", answer.rem_euclid(MODULO));
}
