use shared::read_int;

fn main() {
    let left = read_int();
    let mut stolen = Vec::new();
    let mut first = 1;

    while first * first * first <= left {
        if left % first == 0 {
            let rest = left / first;
            let mut second = first;

            while second * second <= rest {
                if rest % second == 0 {
                    let sides = [first, second, rest / second];

                    for high in sides {
                        let others = sides.iter().sum::<i64>() - high;
                        stolen.push((high + 1) * (left / high + 2 * others + 4) - left);
                    }
                }

                second += 1;
            }
        }

        first += 1;
    }

    stolen.sort();
    println!("{} {}", stolen[0], stolen[stolen.len() - 1]);
}
