use shared::read_triple;

const MODULO: i64 = 998_244_353;

/// The least number of Fibonacci numbers with such a sum.
fn least(numbers: &[usize], sum: usize) -> usize {
    let mut rest = sum;
    let mut count = 0;

    for number in numbers[1..].iter().rev() {
        if *number <= rest {
            rest -= number;
            count += 1;
        }
    }

    count
}

fn main() {
    let (chips, points, cost) = read_triple();
    let (chips, points) = (chips as usize, points as usize);
    let mut numbers = vec![1, 1];

    while numbers[numbers.len() - 1] <= 55 * chips {
        numbers.push(numbers[numbers.len() - 1] + numbers[numbers.len() - 2]);
    }

    let heaviest = numbers[points - 1];
    let width = heaviest * chips + 1;
    // The ways to put the taken chips on the first points, by the sum.
    let mut cells = vec![vec![0; width]; points];

    for row in &mut cells {
        row[0] = 1;
    }

    for taken in 1..=chips {
        for point in 0..points {
            let step = numbers[point];

            for sum in (0..=heaviest * taken).rev() {
                let before = if point > 0 { cells[point - 1][sum] } else { 0 };
                let moved = if sum >= step { cells[point][sum - step] } else { 0 };
                cells[point][sum] = (before + moved) % MODULO;
            }
        }
    }

    let good = (0..width).filter(|sum| least(&numbers, *sum) as i64 == cost);
    println!("{}", good.map(|sum| cells[points - 1][sum]).sum::<i64>() % MODULO);
}
