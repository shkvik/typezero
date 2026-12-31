use shared::read_int;

fn bars(talls: i64, wides: i64, sizes: (i64, i64, i64)) -> i64 {
    if talls == 0 && wides == 0 {
        return 0;
    }

    let (length, tall, wide) = sizes;
    let mut best = 6;

    for a in 0..=talls {
        for b in 0..=wides {
            if a + b > 0 && a * tall + b * wide <= length {
                best = best.min(1 + bars(talls - a, wides - b, sizes));
            }
        }
    }

    best
}

fn main() {
    let length = read_int();
    let tall = read_int();
    let wide = read_int();
    println!("{}", bars(4, 2, (length, tall, wide)));
}
