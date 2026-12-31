use shared::read_pair;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn balls(step: i64, boxes: i64) -> i64 {
    let divisor = common(step, boxes);
    let mut sum = if divisor > 1 { boxes } else { 0 };

    for round in 0..step / divisor {
        let from = round * boxes / (step - 1) + 1;
        let to = ((round + 1) * boxes - 1) / step;

        if from <= to {
            let count = to - from + 1;
            sum += (from + to) * count / 2 * step - round * boxes * count;
        }
    }

    sum
}

fn main() {
    let (boxes, most) = read_pair();
    let mut best = 1;
    let mut largest = 0;

    for step in 2..=most {
        let own = balls(step, boxes);

        if own > largest {
            largest = own;
            best = step;
        }
    }

    println!("{best}");
}
