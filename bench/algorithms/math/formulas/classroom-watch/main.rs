use shared::read_int;

fn main() {
    let sum = read_int();
    let mut found = Vec::new();

    for number in (sum - 100).max(1)..=sum {
        let mut own = number;
        let mut rest = number;

        while rest > 0 {
            own += rest % 10;
            rest /= 10;
        }
        if own == sum {
            found.push(number);
        }
    }

    println!("{}", found.len());

    for number in found {
        println!("{number}");
    }
}
