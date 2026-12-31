use shared::read_pair;

fn build(value: i64, digits: i64, lucky: &mut Vec<i64>) {
    if digits > 0 {
        lucky.push(value);
    }
    if digits < 10 {
        build(value * 10 + 4, digits + 1, lucky);
        build(value * 10 + 7, digits + 1, lucky);
    }
}

fn main() {
    let (from, to) = read_pair();
    let mut lucky = Vec::new();
    build(0, 0, &mut lucky);
    lucky.sort();
    let mut answer = 0;
    let mut place = from;

    for number in lucky {
        let last = number.min(to);

        if last >= place {
            answer += number * (last - place + 1);
            place = last + 1;
        }
    }

    println!("{answer}");
}
