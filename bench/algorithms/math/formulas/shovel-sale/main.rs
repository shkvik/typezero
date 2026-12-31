use shared::read_int;

fn main() {
    let shovels = read_int();
    let most = 2 * shovels - 1;
    let mut unit = 1;

    while unit * 10 - 1 <= most {
        unit *= 10;
    }

    let mut pairs = 0;

    if unit == 1 {
        pairs = shovels * (shovels - 1) / 2;
    } else {
        for sum in (unit - 1..=most).step_by(unit as usize) {
            let high = shovels.min(sum - 1);
            let low = sum / 2 + 1;
            pairs += (high - low + 1).max(0);
        }
    }

    println!("{pairs}");
}
