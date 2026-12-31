use shared::read_pair;

fn main() {
    let (rows, columns) = read_pair();
    let columns = columns as usize;
    let mut seen = vec![false; 20 * columns + 1];
    let mut distinct = vec![0];
    let mut found = 0;

    for factor in 1..20 {
        for column in 1..=columns {
            let place = &mut seen[factor * column];
            found += !*place as i64;
            *place = true;
        }

        distinct.push(found);
    }

    let mut taken = vec![false; rows as usize + 1];
    let mut answer = 1;

    for base in 2..=rows {
        if taken[base as usize] {
            continue;
        }

        let mut powers = 0;
        let mut value = base;

        while value <= rows {
            taken[value as usize] = true;
            powers += 1;
            value *= base;
        }

        answer += distinct[powers];
    }

    println!("{answer}");
}
