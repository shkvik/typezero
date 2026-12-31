use shared::read_triple;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn ties(most: i64, first: i64, second: i64) -> i64 {
    let least = first.min(second);
    let part = first / common(first, second);

    if part > most / second {
        return most.min(least - 1);
    }

    let cycle = part * second;
    most / cycle * least + least.min(most % cycle + 1) - 1
}

fn main() {
    let (most, first, second) = read_triple();
    let count = ties(most, first, second);
    let divisor = common(count, most);
    println!("{}/{}", count / divisor, most / divisor);
}
