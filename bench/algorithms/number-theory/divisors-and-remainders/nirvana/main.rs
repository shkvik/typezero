use shared::read_int;

fn product(value: i64) -> i64 {
    if value == 0 {
        1
    } else {
        product(value / 10) * (value % 10)
    }
}

fn main() {
    let most = read_int();
    let mut best = product(most);
    let mut unit = 10;

    while unit <= most {
        best = best.max(product(most / unit * unit - 1));
        unit *= 10;
    }

    println!("{best}");
}
