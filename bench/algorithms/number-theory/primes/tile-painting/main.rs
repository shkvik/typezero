use shared::read_int;

fn colors(length: i64) -> i64 {
    let mut factor = 2;

    while factor * factor <= length {
        if length % factor == 0 {
            let mut rest = length;

            while rest % factor == 0 {
                rest /= factor;
            }

            return if rest == 1 { factor } else { 1 };
        }

        factor += 1;
    }

    length
}

fn main() {
    println!("{}", colors(read_int()));
}
