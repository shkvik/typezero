use shared::{power, read_ints, read_pair, Factorials};

const MODULO: i64 = 998_244_353;

/// The part with the whole power of the bar and the part with a power less by one.
struct Term {
    own: i64,
    less: i64,
}

fn terms_of(bar: i64, longest: i64, inverse_total: i64, factorials: &Factorials) -> Vec<Term> {
    let mut terms = vec![Term { own: 1, less: 0 }];

    for cuts in (1..).take_while(|cuts| bar - cuts * longest > 0) {
        let weight = (bar - cuts * longest) * inverse_total % MODULO;
        let sign = if cuts % 2 == 0 { 1 } else { MODULO - 1 };
        let near = sign * power(weight, cuts - 1, MODULO) % MODULO;
        let whole = power(factorials.of(cuts), MODULO - 2, MODULO);
        let least = power(factorials.of(cuts - 1), MODULO - 2, MODULO);
        terms.push(Term { own: near * weight % MODULO * whole % MODULO, less: near * least % MODULO });
    }

    terms
}

fn main() {
    let (_, longest) = read_pair();
    let bars = read_ints();
    let total: i64 = bars.iter().sum();
    let pieces = total / longest + 1;
    let factorials = Factorials::new(pieces + 1, MODULO);
    let inverse_total = power(total, MODULO - 2, MODULO);
    let width = bars.len() + 1;
    let mut sums = vec![vec![0; width]; 1];
    sums[0][0] = 1;

    for bar in &bars {
        let terms = terms_of(*bar, longest, inverse_total, &factorials);
        let mut next = vec![vec![0; width]; sums.len() + terms.len() - 1];

        for (cuts, row) in sums.iter().enumerate() {
            for (lower, value) in row.iter().enumerate().filter(|(_, value)| **value != 0) {
                for (more, term) in terms.iter().enumerate() {
                    let goal = &mut next[cuts + more];
                    goal[lower] = (goal[lower] + value * term.own) % MODULO;

                    if lower + 1 < width {
                        goal[lower + 1] = (goal[lower + 1] + value * term.less) % MODULO;
                    }
                }
            }
        }

        sums = next;
    }

    let mut expected = 0;

    for (cuts, row) in sums.iter().enumerate().skip(1) {
        let share = cuts as i64 * longest % MODULO * inverse_total % MODULO;
        let inverse = power(share, MODULO - 2, MODULO);

        for (lower, value) in row.iter().enumerate().take(cuts + 1) {
            let degree = (cuts - lower) as i64;
            let scale = factorials.of(degree) * power(inverse, degree + 1, MODULO) % MODULO;
            expected = (expected + value * scale) % MODULO;
        }
    }

    println!("{}", (MODULO - expected) % MODULO);
}
