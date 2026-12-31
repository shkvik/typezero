use shared::read_int;

fn main() {
    let number = read_int() as usize;
    let count = number / 2;
    let mut primes = vec!["2"; count];

    if number % 2 == 1 {
        primes[count - 1] = "3";
    }

    println!("{}\n{}", count, primes.join(" "));
}
