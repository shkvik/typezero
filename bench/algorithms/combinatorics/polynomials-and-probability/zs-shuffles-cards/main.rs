use shared::read_pair;

const MODULO: i64 = 998_244_353;

fn main() {
    let (cards, jokers) = read_pair();
    let mut inverses = vec![0, 1];
    let mut harmonic = 1;

    for index in 2..=cards.max(jokers + 1) {
        let own = (MODULO - MODULO / index) * inverses[(MODULO % index) as usize] % MODULO;
        inverses.push(own);

        if index <= cards {
            harmonic = (harmonic + own) % MODULO;
        }
    }

    let draws = cards * inverses[jokers as usize + 1] % MODULO + 1;
    println!("{}", draws * ((jokers * harmonic + 1) % MODULO) % MODULO);
}
