use shared::read_pair;

fn zeros_by(number: i64, prime: i64, times: i64) -> i64 {
    let mut total = 0;
    let mut left = number / prime;

    while left > 0 {
        total += left;
        left /= prime;
    }

    total / times
}

fn main() {
    let (number, mut rest) = read_pair();
    let mut answer = i64::MAX;
    let mut prime = 2;

    while prime * prime <= rest {
        let mut times = 0;

        while rest % prime == 0 {
            rest /= prime;
            times += 1;
        }
        if times > 0 {
            answer = answer.min(zeros_by(number, prime, times));
        }

        prime += 1;
    }
    if rest > 1 {
        answer = answer.min(zeros_by(number, rest, 1));
    }

    println!("{answer}");
}
