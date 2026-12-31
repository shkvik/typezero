use shared::read_int;

fn main() {
    let mut left = read_int();
    let divisor = read_int();
    let step = read_int();
    let split = read_int();
    let mut spent = 0;

    while left > 1 {
        if divisor == 1 || left < divisor {
            spent += (left - 1) * step;
            break;
        }

        let rest = left % divisor;
        let next = left / divisor;
        spent += rest * step + split.min((left - rest - next) * step);
        left = next;
    }

    println!("{spent}");
}
