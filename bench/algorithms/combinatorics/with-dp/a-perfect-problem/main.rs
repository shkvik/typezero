use shared::{power, read_pair};

/// The arrays with the given smallest number, over the factorial of their size.
fn count_with(size: usize, smallest: usize, inverses: &[i64], modulo: i64) -> i64 {
    let mut ways = vec![vec![0; smallest + 1]; size + 1];

    for taken in 1..=size.min(smallest) {
        ways[taken][0] = inverses[taken];
    }

    for value in smallest + 1..=size + 1 {
        let extra = value - smallest;
        let mut next = ways.clone();

        for count in 1..=size {
            for sum in 0..=smallest {
                let way = ways[count][sum];

                if way == 0 {
                    continue;
                }

                for taken in 1..=size - count {
                    let total = sum + taken * extra;
                    let all = count + taken;

                    if total > smallest || all > value || total > smallest * (value - all) {
                        break;
                    }

                    next[all][total] = (next[all][total] + way * inverses[taken]) % modulo;
                }
            }
        }

        ways = next;
    }

    ways[size].iter().sum::<i64>() % modulo
}

fn main() {
    let (size, modulo) = read_pair();
    let mut inverses = vec![1];

    for index in 1..=size {
        inverses.push(inverses[index as usize - 1] * power(index, modulo - 2, modulo) % modulo);
    }

    let mut total = 0;

    for smallest in 1..=size {
        let rest = size - smallest;

        if rest * (rest + 1) / 2 <= smallest {
            total += count_with(size as usize, smallest as usize, &inverses, modulo);
        }
    }

    println!("{}", ((1..=size).fold(total % modulo, |total, index| total * index % modulo) + 1) % modulo);
}
